// VerBumpShellExt.cpp — Native Windows 10/11 Explorer Context Menu (IExplorerCommand)
// Compiled with MSVC x64 (/O2 /MT /LD) for MSIX desktop4:FileExplorerContextMenus.
// Zero external dependencies beyond standard Windows SDK (ole32, shell32, shlwapi).

#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <shellapi.h>
#include <shobjidl.h>
#include <shlobj.h>
#include <shlwapi.h>
#include <objbase.h>
#include <atomic>
#include <string>
#include <vector>

#pragma comment(lib, "ole32.lib")
#pragma comment(lib, "shell32.lib")
#pragma comment(lib, "shlwapi.lib")

// Fixed CLSIDs matching msix/AppxManifest.xml
// {7E4A8F12-3B61-4C9E-9A25-8D1F4E20B101}
static const GUID CLSID_VerBumpOpenFolder  = { 0x7e4a8f12, 0x3b61, 0x4c9e, { 0x9a, 0x25, 0x8d, 0x1f, 0x4e, 0x20, 0xb1, 0x01 } };
// {7E4A8F12-3B61-4C9E-9A25-8D1F4E20B102}
static const GUID CLSID_VerBumpOpenFile    = { 0x7e4a8f12, 0x3b61, 0x4c9e, { 0x9a, 0x25, 0x8d, 0x1f, 0x4e, 0x20, 0xb1, 0x02 } };
// {7E4A8F12-3B61-4C9E-9A25-8D1F4E20B103}
static const GUID CLSID_VerBumpBumpVersion = { 0x7e4a8f12, 0x3b61, 0x4c9e, { 0x9a, 0x25, 0x8d, 0x1f, 0x4e, 0x20, 0xb1, 0x03 } };

static HMODULE g_hModule = nullptr;
static std::atomic<long> g_refCount{ 0 };

// ── Helpers ──────────────────────────────────────────────────────────────────

static std::wstring GetModuleDir() {
    wchar_t buf[MAX_PATH] = {};
    if (GetModuleFileNameW(g_hModule, buf, MAX_PATH) == 0) return L"";
    PathRemoveFileSpecW(buf);
    return buf;
}

static std::wstring GetIniPath() {
    wchar_t appData[MAX_PATH] = {};
    if (SUCCEEDED(SHGetFolderPathW(nullptr, CSIDL_APPDATA, nullptr, SHGFP_TYPE_CURRENT, appData))) {
        std::wstring p = appData;
        p += L"\\VerBump\\shell-menu.ini";
        return p;
    }
    return L"";
}

static bool IsMenuOptionEnabled(const wchar_t* key) {
    std::wstring ini = GetIniPath();
    if (ini.empty()) return true;
    // Default = 1 (enabled out of the box on Store install)
    return GetPrivateProfileIntW(L"ShellMenu", key, 1, ini.c_str()) != 0;
}

static bool IsGerman() {
    std::wstring ini = GetIniPath();
    if (!ini.empty()) {
        wchar_t lang[16] = {};
        GetPrivateProfileStringW(L"ShellMenu", L"lang", L"", lang, 16, ini.c_str());
        if (_wcsicmp(lang, L"de") == 0) return true;
        if (_wcsicmp(lang, L"en") == 0) return false;
    }
    return PRIMARYLANGID(GetUserDefaultUILanguage()) == LANG_GERMAN;
}

static std::wstring GetIconLocation() {
    std::wstring dir = GetModuleDir();
    if (dir.empty()) return L"";
    return dir + L"\\VerBump.exe,0";
}

static std::wstring GetExeToLaunch() {
    // Prefer AppExecutionAlias so VerBump starts with full MSIX package identity
    wchar_t localAppData[MAX_PATH] = {};
    if (SUCCEEDED(SHGetFolderPathW(nullptr, CSIDL_LOCAL_APPDATA, nullptr, SHGFP_TYPE_CURRENT, localAppData))) {
        std::wstring alias = localAppData;
        alias += L"\\Microsoft\\WindowsApps\\verbump.exe";
        if (GetFileAttributesW(alias.c_str()) != INVALID_FILE_ATTRIBUTES)
            return alias;
    }
    std::wstring dir = GetModuleDir();
    if (!dir.empty()) return dir + L"\\VerBump.exe";
    return L"verbump.exe";
}

static void LaunchVerBump(const std::wstring& args) {
    std::wstring exe = GetExeToLaunch();
    ShellExecuteW(nullptr, L"open", exe.c_str(), args.c_str(), nullptr, SW_SHOWNORMAL);
}

static bool GetFirstItemPath(IShellItemArray* psiItemArray, std::wstring& outPath) {
    if (!psiItemArray) return false;
    DWORD count = 0;
    if (FAILED(psiItemArray->GetCount(&count)) || count == 0) return false;
    IShellItem* item = nullptr;
    if (FAILED(psiItemArray->GetItemAt(0, &item)) || !item) return false;
    PWSTR pszPath = nullptr;
    HRESULT hr = item->GetDisplayName(SIGDN_FILESYSPATH, &pszPath);
    item->Release();
    if (FAILED(hr) || !pszPath) return false;
    outPath = pszPath;
    CoTaskMemFree(pszPath);
    return !outPath.empty();
}

static bool GetFolderPathFromSite(IUnknown* site, std::wstring& outPath) {
    if (!site) return false;
    IServiceProvider* sp = nullptr;
    if (FAILED(site->QueryInterface(IID_PPV_ARGS(&sp))) || !sp) return false;

    IShellBrowser* browser = nullptr;
    HRESULT hr = sp->QueryService(SID_STopLevelBrowser, IID_PPV_ARGS(&browser));
    sp->Release();
    if (FAILED(hr) || !browser) return false;

    IShellView* view = nullptr;
    hr = browser->QueryActiveShellView(&view);
    browser->Release();
    if (FAILED(hr) || !view) return false;

    IFolderView* folderView = nullptr;
    hr = view->QueryInterface(IID_PPV_ARGS(&folderView));
    view->Release();
    if (FAILED(hr) || !folderView) return false;

    IPersistFolder2* persistFolder = nullptr;
    hr = folderView->GetFolder(IID_PPV_ARGS(&persistFolder));
    folderView->Release();
    if (FAILED(hr) || !persistFolder) return false;

    PIDLIST_ABSOLUTE pidl = nullptr;
    hr = persistFolder->GetCurFolder(&pidl);
    persistFolder->Release();
    if (FAILED(hr) || !pidl) return false;

    wchar_t pathBuf[MAX_PATH] = {};
    bool ok = SHGetPathFromIDListW(pidl, pathBuf) != FALSE;
    CoTaskMemFree(pidl);
    if (ok) outPath = pathBuf;
    return ok && !outPath.empty();
}

static std::wstring GetFileNameOnly(const std::wstring& fullPath) {
    const wchar_t* name = PathFindFileNameW(fullPath.c_str());
    return name ? std::wstring(name) : L"";
}

static bool IsVersionFile(const std::wstring& fullPath) {
    return _wcsicmp(GetFileNameOnly(fullPath).c_str(), L"VERSION") == 0;
}

static bool IsSettingsFile(const std::wstring& fullPath) {
    std::wstring name = GetFileNameOnly(fullPath);
    return _wcsicmp(name.c_str(), L"verbump-settings.json") == 0 ||
           _wcsicmp(name.c_str(), L"verbump-settings.json5") == 0;
}

// ── Base Command Implementation ──────────────────────────────────────────────

class BaseCommand : public IExplorerCommand, public IObjectWithSite {
protected:
    std::atomic<ULONG> m_ref{ 1 };
    IUnknown* m_site = nullptr;

    virtual ~BaseCommand() {
        if (m_site) { m_site->Release(); m_site = nullptr; }
        g_refCount--;
    }

public:
    BaseCommand() { g_refCount++; }

    // IUnknown
    IFACEMETHODIMP QueryInterface(REFIID riid, void** ppv) override {
        if (!ppv) return E_POINTER;
        if (riid == IID_IUnknown || riid == IID_IExplorerCommand) {
            *ppv = static_cast<IExplorerCommand*>(this);
        } else if (riid == IID_IObjectWithSite) {
            *ppv = static_cast<IObjectWithSite*>(this);
        } else {
            *ppv = nullptr;
            return E_NOINTERFACE;
        }
        AddRef();
        return S_OK;
    }

    IFACEMETHODIMP_(ULONG) AddRef() override { return ++m_ref; }
    IFACEMETHODIMP_(ULONG) Release() override {
        ULONG r = --m_ref;
        if (r == 0) delete this;
        return r;
    }

    // IObjectWithSite
    IFACEMETHODIMP SetSite(IUnknown* pUnkSite) override {
        if (m_site) { m_site->Release(); m_site = nullptr; }
        m_site = pUnkSite;
        if (m_site) m_site->AddRef();
        return S_OK;
    }

    IFACEMETHODIMP GetSite(REFIID riid, void** ppvSite) override {
        if (!ppvSite) return E_POINTER;
        *ppvSite = nullptr;
        return m_site ? m_site->QueryInterface(riid, ppvSite) : E_FAIL;
    }

    // IExplorerCommand defaults
    IFACEMETHODIMP GetIcon(IShellItemArray*, LPWSTR* ppszIcon) override {
        std::wstring icon = GetIconLocation();
        if (icon.empty()) { *ppszIcon = nullptr; return E_NOTIMPL; }
        return SHStrDupW(icon.c_str(), ppszIcon);
    }

    IFACEMETHODIMP GetToolTip(IShellItemArray*, LPWSTR* ppszInfotip) override {
        *ppszInfotip = nullptr;
        return E_NOTIMPL;
    }

    IFACEMETHODIMP GetCanonicalName(GUID* pguidCommandName) override {
        *pguidCommandName = GUID_NULL;
        return E_NOTIMPL;
    }

    IFACEMETHODIMP GetFlags(EXPCMDFLAGS* pFlags) override {
        *pFlags = ECF_DEFAULT;
        return S_OK;
    }

    IFACEMETHODIMP EnumSubCommands(IEnumExplorerCommand** ppEnum) override {
        *ppEnum = nullptr;
        return E_NOTIMPL;
    }
};

// ── 1. Open Folder Command (Directory & Directory\Background) ────────────────

class OpenFolderCommand : public BaseCommand {
public:
    IFACEMETHODIMP GetTitle(IShellItemArray*, LPWSTR* ppszName) override {
        return SHStrDupW(IsGerman() ? L"Mit VerBump \u00f6ffnen" : L"Open with VerBump", ppszName);
    }

    IFACEMETHODIMP GetState(IShellItemArray*, BOOL, EXPCMDSTATE* pCmdState) override {
        *pCmdState = IsMenuOptionEnabled(L"folder") ? ECS_ENABLED : ECS_HIDDEN;
        return S_OK;
    }

    IFACEMETHODIMP Invoke(IShellItemArray* psiItemArray, IBindCtx*) override {
        std::wstring path;
        if (!GetFirstItemPath(psiItemArray, path)) {
            GetFolderPathFromSite(m_site, path);
        }
        if (!path.empty()) {
            LaunchVerBump(L"\"" + path + L"\"");
        }
        return S_OK;
    }
};

// ── 2. Open File Command (VERSION & verbump-settings.json/.json5) ────────────

class OpenFileCommand : public BaseCommand {
public:
    IFACEMETHODIMP GetTitle(IShellItemArray*, LPWSTR* ppszName) override {
        return SHStrDupW(IsGerman() ? L"In VerBump \u00f6ffnen" : L"Open in VerBump", ppszName);
    }

    IFACEMETHODIMP GetState(IShellItemArray* psiItemArray, BOOL, EXPCMDSTATE* pCmdState) override {
        std::wstring path;
        if (GetFirstItemPath(psiItemArray, path)) {
            if (IsVersionFile(path) && IsMenuOptionEnabled(L"version")) {
                *pCmdState = ECS_ENABLED;
                return S_OK;
            }
            if (IsSettingsFile(path) && IsMenuOptionEnabled(L"settings")) {
                *pCmdState = ECS_ENABLED;
                return S_OK;
            }
        }
        *pCmdState = ECS_HIDDEN;
        return S_OK;
    }

    IFACEMETHODIMP Invoke(IShellItemArray* psiItemArray, IBindCtx*) override {
        std::wstring path;
        if (GetFirstItemPath(psiItemArray, path)) {
            LaunchVerBump(L"\"" + path + L"\"");
        }
        return S_OK;
    }
};

// ── 3. Bump Sub-Command (Major + / Minor + / Patch +) ────────────────────────

class BumpPartSubCommand : public BaseCommand {
    std::wstring m_title;
    int m_part;
public:
    BumpPartSubCommand(const wchar_t* title, int part) : m_title(title), m_part(part) {}

    IFACEMETHODIMP GetTitle(IShellItemArray*, LPWSTR* ppszName) override {
        return SHStrDupW(m_title.c_str(), ppszName);
    }

    IFACEMETHODIMP GetIcon(IShellItemArray*, LPWSTR* ppszIcon) override {
        *ppszIcon = nullptr;
        return E_NOTIMPL;
    }

    IFACEMETHODIMP GetState(IShellItemArray*, BOOL, EXPCMDSTATE* pCmdState) override {
        *pCmdState = ECS_ENABLED;
        return S_OK;
    }

    IFACEMETHODIMP Invoke(IShellItemArray* psiItemArray, IBindCtx*) override {
        std::wstring path;
        if (GetFirstItemPath(psiItemArray, path)) {
            LaunchVerBump(L"\"" + path + L"\" --bump=" + std::to_wstring(m_part));
        }
        return S_OK;
    }
};

class BumpEnumCommands : public IEnumExplorerCommand {
    std::atomic<ULONG> m_ref{ 1 };
    std::vector<IExplorerCommand*> m_commands;
    size_t m_index = 0;

    ~BumpEnumCommands() {
        for (auto* c : m_commands) c->Release();
        g_refCount--;
    }

public:
    BumpEnumCommands() {
        g_refCount++;
        m_commands.push_back(new BumpPartSubCommand(L"Major +", 1));
        m_commands.push_back(new BumpPartSubCommand(L"Minor +", 2));
        m_commands.push_back(new BumpPartSubCommand(L"Patch +", 3));
    }

    IFACEMETHODIMP QueryInterface(REFIID riid, void** ppv) override {
        if (!ppv) return E_POINTER;
        if (riid == IID_IUnknown || riid == IID_IEnumExplorerCommand) {
            *ppv = static_cast<IEnumExplorerCommand*>(this);
            AddRef();
            return S_OK;
        }
        *ppv = nullptr;
        return E_NOINTERFACE;
    }

    IFACEMETHODIMP_(ULONG) AddRef() override { return ++m_ref; }
    IFACEMETHODIMP_(ULONG) Release() override {
        ULONG r = --m_ref;
        if (r == 0) delete this;
        return r;
    }

    IFACEMETHODIMP Next(ULONG celt, IExplorerCommand** pUICommand, ULONG* pceltFetched) override {
        ULONG fetched = 0;
        while (fetched < celt && m_index < m_commands.size()) {
            pUICommand[fetched] = m_commands[m_index++];
            pUICommand[fetched]->AddRef();
            fetched++;
        }
        if (pceltFetched) *pceltFetched = fetched;
        return (fetched == celt) ? S_OK : S_FALSE;
    }

    IFACEMETHODIMP Skip(ULONG celt) override {
        m_index = (m_index + celt < m_commands.size()) ? m_index + celt : m_commands.size();
        return (m_index < m_commands.size()) ? S_OK : S_FALSE;
    }

    IFACEMETHODIMP Reset() override { m_index = 0; return S_OK; }

    IFACEMETHODIMP Clone(IEnumExplorerCommand** ppenum) override {
        *ppenum = nullptr;
        return E_NOTIMPL;
    }
};

// ── 4. Bump Version Parent Command (VERSION files only) ──────────────────────

class BumpVersionCommand : public BaseCommand {
public:
    IFACEMETHODIMP GetTitle(IShellItemArray*, LPWSTR* ppszName) override {
        return SHStrDupW(IsGerman() ? L"Version erh\u00f6hen" : L"Bump version", ppszName);
    }

    IFACEMETHODIMP GetState(IShellItemArray* psiItemArray, BOOL, EXPCMDSTATE* pCmdState) override {
        std::wstring path;
        if (GetFirstItemPath(psiItemArray, path) && IsVersionFile(path) && IsMenuOptionEnabled(L"version")) {
            *pCmdState = ECS_ENABLED;
            return S_OK;
        }
        *pCmdState = ECS_HIDDEN;
        return S_OK;
    }

    IFACEMETHODIMP GetFlags(EXPCMDFLAGS* pFlags) override {
        *pFlags = ECF_HASSUBCOMMANDS;
        return S_OK;
    }

    IFACEMETHODIMP Invoke(IShellItemArray*, IBindCtx*) override { return S_OK; }

    IFACEMETHODIMP EnumSubCommands(IEnumExplorerCommand** ppEnum) override {
        if (!ppEnum) return E_POINTER;
        *ppEnum = new BumpEnumCommands();
        return S_OK;
    }
};

// ── Class Factory & DLL Entry Points ─────────────────────────────────────────

enum class CommandKind { OpenFolder, OpenFile, BumpVersion };

class CommandClassFactory : public IClassFactory {
    std::atomic<ULONG> m_ref{ 1 };
    CommandKind m_kind;

    ~CommandClassFactory() { g_refCount--; }

public:
    explicit CommandClassFactory(CommandKind kind) : m_kind(kind) { g_refCount++; }

    IFACEMETHODIMP QueryInterface(REFIID riid, void** ppv) override {
        if (!ppv) return E_POINTER;
        if (riid == IID_IUnknown || riid == IID_IClassFactory) {
            *ppv = static_cast<IClassFactory*>(this);
            AddRef();
            return S_OK;
        }
        *ppv = nullptr;
        return E_NOINTERFACE;
    }

    IFACEMETHODIMP_(ULONG) AddRef() override { return ++m_ref; }
    IFACEMETHODIMP_(ULONG) Release() override {
        ULONG r = --m_ref;
        if (r == 0) delete this;
        return r;
    }

    IFACEMETHODIMP CreateInstance(IUnknown* pUnkOuter, REFIID riid, void** ppv) override {
        if (pUnkOuter) return CLASS_E_NOAGGREGATION;
        IExplorerCommand* cmd = nullptr;
        switch (m_kind) {
            case CommandKind::OpenFolder:  cmd = new OpenFolderCommand(); break;
            case CommandKind::OpenFile:    cmd = new OpenFileCommand(); break;
            case CommandKind::BumpVersion: cmd = new BumpVersionCommand(); break;
        }
        HRESULT hr = cmd->QueryInterface(riid, ppv);
        cmd->Release();
        return hr;
    }

    IFACEMETHODIMP LockServer(BOOL fLock) override {
        if (fLock) g_refCount++; else g_refCount--;
        return S_OK;
    }
};

BOOL APIENTRY DllMain(HMODULE hModule, DWORD reason, LPVOID) {
    if (reason == DLL_PROCESS_ATTACH) {
        g_hModule = hModule;
        DisableThreadLibraryCalls(hModule);
    }
    return TRUE;
}

STDAPI DllCanUnloadNow() {
    return (g_refCount == 0) ? S_OK : S_FALSE;
}

STDAPI DllGetClassObject(REFCLSID rclsid, REFIID riid, void** ppv) {
    if (!ppv) return E_POINTER;
    *ppv = nullptr;
    CommandKind kind;
    if (rclsid == CLSID_VerBumpOpenFolder)       kind = CommandKind::OpenFolder;
    else if (rclsid == CLSID_VerBumpOpenFile)    kind = CommandKind::OpenFile;
    else if (rclsid == CLSID_VerBumpBumpVersion) kind = CommandKind::BumpVersion;
    else return CLASS_E_CLASSNOTAVAILABLE;

    auto* factory = new CommandClassFactory(kind);
    HRESULT hr = factory->QueryInterface(riid, ppv);
    factory->Release();
    return hr;
}
