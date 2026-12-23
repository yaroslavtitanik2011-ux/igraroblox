#include <windows.h>
#include <string>

static void WriteLog(const std::wstring& text) {
    wchar_t modulePath[MAX_PATH];
    GetModuleFileNameW(nullptr, modulePath, MAX_PATH);
    std::wstring dir(modulePath);
    size_t pos = dir.find_last_of(L"\\/");
    if (pos != std::wstring::npos) dir = dir.substr(0, pos + 1);
    std::wstring logPath = dir + L"inject_log.txt";

    HANDLE hFile = CreateFileW(logPath.c_str(), FILE_APPEND_DATA,
                               FILE_SHARE_READ, nullptr, OPEN_ALWAYS,
                               FILE_ATTRIBUTE_NORMAL, nullptr);
    if (hFile == INVALID_HANDLE_VALUE) return;
    DWORD written = 0;
    WriteFile(hFile, text.c_str(), (DWORD)(text.size() * sizeof(wchar_t)),
              &written, nullptr);
    CloseHandle(hFile);
}

DWORD WINAPI MainThread(LPVOID) {
    WriteLog(L"[+] payload.dll loaded into process\n");
    return 0;
}

BOOL APIENTRY DllMain(HMODULE hMod, DWORD reason, LPVOID) {
    if (reason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(hMod);
        CreateThread(nullptr, 0, MainThread, nullptr, 0, nullptr);
    }
    return TRUE;
}
