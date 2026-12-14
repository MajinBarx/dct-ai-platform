#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <cwchar>

static double reserved;
static int64_t spent;

template<class T> static T readField(const char* object, size_t offset) {
    T value;
    memcpy(&value, object + offset, sizeof value);
    return value;
}

// Host save stores the percentage and previous pin in the rack's custom label.
// The stock loop has already checked power, working state, connectivity and TPS.
extern "C" void contribute(float rate, float seconds, const char* rack, char* projects) {
    double credit = double(rate) * seconds;
    if (readField<int>(rack, 0x4b4) == -1 && rack[0x4b8] &&
        rack[0x5d2] == 0 && rack[0x5d3] == 0 && credit > 0 && std::isfinite(credit)) {
        auto s = readField<const wchar_t*>(rack, 0x3b0);
        if (s && readField<int>(rack, 0x3b8) >= 11 && !wcsncmp(s,L"[AI",3) && (s[3]==L' ' || s[3]==L':') &&
            s[4]>=48 && s[4]<=49 && s[5]>=48 && s[5]<=57 && s[6]>=48 && s[6]<=57 &&
            s[7]=='%' && s[8]==']' && s[9]==' ') {
            int pct = (s[4]-48)*100 + (s[5]-48)*10 + s[6]-48;
            if (pct <= 100) {
                double part = credit * (pct / 100.0);
                reserved += part;
                credit -= part;
            }
        }
    }
    auto total = readField<double>(projects,0x168) + credit;
    memcpy(projects+0x168,&total,sizeof total);
}

extern "C" int64_t serve(int64_t requested) {
    if (requested <= 0 || reserved < 1) return 0;
    auto paid = reserved >= double(requested) ? requested : int64_t(reserved);
    reserved -= paid;
    spent += paid;
    return paid;
}

#ifdef ACCOUNTING_TEST
#include <cassert>
extern "C" void testRack(float,float,const char*,char*);
extern "C" int64_t testPlatform(int64_t);
int main() {
    char rack[0x710]{}, projects[0x200]{};
    wchar_t label[32];
    const wchar_t* ptr = label;
    memcpy(rack+0x3b0,&ptr,sizeof ptr);
    rack[0x3b8]=11;
    memset(rack+0x4b4,255,4);
    rack[0x4b8]=1;
    for(int pct=0;pct<=100;++pct) {
        swprintf(label,32,L"[AI:%03d%%] ",pct);
        reserved=spent=0;
        memset(projects,0,sizeof projects);
        for(int i=0;i<8;++i) testRack(100,0.125f,rack,projects);
        assert(std::abs(reserved-pct)<1e-10);
        rack[0x4b8]=0;
        testRack(100,1,rack,projects);
        rack[0x4b8]=1;
        assert(std::abs(readField<double>(projects,0x168)+reserved-200)<1e-10);
        testPlatform(17);testPlatform(100);
        assert(testPlatform(1)==0 && std::abs(spent+reserved-pct)<1e-10);
    }
    rack[0x5d2]=2;testRack(100,1,rack,projects);
    rack[0x5d2]=0;rack[0x4b4]=1;testRack(100,1,rack,projects);
    assert(testPlatform(1)==0);
    memset(rack+0x4b4,255,4);
    testRack(0,10,rack,projects);
    assert(testPlatform(1)==0);
    testRack(42,1,rack,projects);
    assert(testPlatform(15)==15 && testPlatform(100)==27 && testPlatform(1)==0);
}
#else
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <bcrypt.h>
#pragma comment(lib,"bcrypt.lib")
extern "C" const unsigned char rackSite[33], platformSite[62];

static bool supported() {
    wchar_t path[32768];
    if (!GetModuleFileNameW(nullptr,path,32768)) return false;
    auto file=CreateFileW(path,GENERIC_READ,FILE_SHARE_READ|FILE_SHARE_DELETE,nullptr,OPEN_EXISTING,0,nullptr);
    if(file==INVALID_HANDLE_VALUE) return false;
    auto mapping=CreateFileMappingW(file,nullptr,PAGE_READONLY,0,0,nullptr);
    auto size=GetFileSize(file,nullptr);
    CloseHandle(file);
    if(!mapping) return false;
    auto data=(PUCHAR)MapViewOfFile(mapping,FILE_MAP_READ,0,0,0);
    CloseHandle(mapping);
    if(!data) return false;
    unsigned char hash[32];
    auto status=BCryptHash(BCRYPT_SHA256_ALG_HANDLE,nullptr,0,data,size,hash,32);
    UnmapViewOfFile(data);
    const unsigned char build[] = {0x95,0x0c,0xd3,0xbc,0xb7,0xfb,0xdc,0x2b,0x38,0x6c,0xb5,0x05,0x20,0xd1,0xd5,0xce,0xff,0x72,0x17,0xd7,0xc9,0x91,0x93,0x32,0x2e,0xac,0x73,0x8c,0x45,0xde,0x81,0x40};
    HMODULE owner;
    return status==0 && !memcmp(hash,build,32) &&
        GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,
                           reinterpret_cast<LPCWSTR>(rackSite),&owner);
}

// UE4SS embeds Lua without exporting its C API. Return the last N arguments
// from a fixed 16-value Lua stack to transfer one hex digit without file I/O.
static thread_local unsigned char snapshot[95];
static thread_local size_t digit;
#define ENTRY(name) extern "C" __declspec(dllexport) int name(void*)
static bool supportedHost;
ENTRY(ai_bind) {
    static const bool ok=supported();
    if(!ok) return 0;
    supportedHost=true;
    memcpy(snapshot,rackSite,33);
    memcpy(snapshot+33,platformSite,62);
    digit=0;
    return 1;
}
// Check the live instructions, since a ModKit sync can also apply the
// unchanged on-disk templates before our mods_loaded handler runs.
ENTRY(ai_active) {
    auto image = reinterpret_cast<const unsigned char*>(GetModuleHandleW(nullptr));
    if (!image || !supportedHost) return 0;
    return !memcmp(image + 0x4DA3DBD, rackSite, 33) &&
           !memcmp(image + 0x4DA3816, platformSite, 62);
}
ENTRY(ai_reset) { reserved=0; spent=0; return 0; }
ENTRY(ai_stats) {
    auto tokens=int64_t(reserved);
    memcpy(snapshot,&tokens,8);
    memcpy(snapshot+8,&spent,8);
    digit=0;
    return 0;
}
ENTRY(ai_digit) {
    if(digit>=190) return 0;
    auto i=digit++;
    return 1+((snapshot[i/2] >> (i%2 ? 0 : 4)) & 15);
}
#endif
