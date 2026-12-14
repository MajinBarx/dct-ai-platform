#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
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

// "<reserve> <spent>" from an earlier checkpoint. Added, not assigned: racks may
// already have produced between the load and this call.
static bool restore(const char* text) {
    const double limit = 9007199254740992.0;
    char *next, *end;
    double tokens = strtod(text, &next), paid = strtod(next, &end);
    if (next == text || end == next || *end || !(tokens >= 0 && tokens < limit) || !(paid >= 0 && paid < limit))
        return false;
    reserved += tokens;
    spent += int64_t(paid);
    return true;
}

#ifdef ACCOUNTING_TEST
#undef NDEBUG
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
    reserved=3;spent=2;
    for(auto bad:{"","5","5 x","-1 0","0 -1","nan 0","inf 0","1e300 0","1 2 3"}) assert(!restore(bad));
    assert(reserved==3 && spent==2);
    assert(restore("100.5 40") && reserved==103.5 && spent==42);
    assert(testPlatform(1000)==103 && spent==145);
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

// Called through DCT.dll: one text in, one text out. nullptr means refused.
#define ENTRY(name) extern "C" __declspec(dllexport) const char* name(const char* text)
static bool supportedHost;

// The two replacement byte strings for ModKit's patch entries, one per line.
ENTRY(ai_bind) {
    static const bool ok=supported();
    if(!ok) return nullptr;
    supportedHost=true;
    static char hex[(33+62)*3+1];
    char* out=hex;
    auto write=[&](const unsigned char* site,int size) {
        for(int i=0;i<size;++i) out+=snprintf(out,4,"%02X%c",site[i],i+1<size?' ':'\n');
    };
    write(rackSite,33);
    write(platformSite,62);
    return hex;
}

// Check the live instructions, since a ModKit sync can also apply the
// unchanged on-disk templates before our mods_loaded handler runs.
static bool active() {
    auto image = reinterpret_cast<const unsigned char*>(GetModuleHandleW(nullptr));
    return image && supportedHost && !memcmp(image + 0x4DA3DBD, rackSite, 33) &&
           !memcmp(image + 0x4DA3816, platformSite, 62);
}
// "<live 0|1> <reserve> <spent>"
ENTRY(ai_state) {
    static char out[96];
    snprintf(out,sizeof out,"%d %.3f %lld",active(),reserved,static_cast<long long>(spent));
    return out;
}
ENTRY(ai_reset) { reserved=0; spent=0; return ""; }
ENTRY(ai_restore) { return restore(text) ? "" : nullptr; }
#endif
