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

// Rack mode 3 is AI Platform. The game itself only knows 0 to 2.
static const char PLATFORM_MODE = 3;
static bool isPlatform(const char* rack) { return rack[0x5d2] == PLATFORM_MODE; }

using RackCheck = bool (*)(const char*);
static bool stockCheck(const char* rack, size_t slot) {
    return readField<RackCheck>(readField<const char*>(rack, 0), slot)(rack);
}

// The share is part of the rack's saved name: "[AI 050%] Name". Without it the
// rack works for the platform alone until the Lua side writes the name again.
static double share(const char* rack) {
    auto s = readField<const wchar_t*>(rack, 0x3b0);
    if (s && readField<int>(rack, 0x3b8) >= 11 && !wcsncmp(s,L"[AI",3) && (s[3]==L' ' || s[3]==L':') &&
        s[4]>=48 && s[4]<=49 && s[5]>=48 && s[5]<=57 && s[6]>=48 && s[6]<=57 &&
        s[7]=='%' && s[8]==']' && s[9]==' ') {
        int pct = (s[4]-48)*100 + (s[5]-48)*10 + s[6]-48;
        if (pct <= 100) return pct / 100.0;
    }
    return 1;
}

// The same conditions as for a Projects rack: powered, not broken, has output.
static void contribute(const char* rack, char* projects, float seconds) {
    if (!rack[0x4b0] || rack[0x5d0]) return;
    double credit = double(readField<float>(rack, 0x554)) * seconds;
    if (!(credit > 0) || !std::isfinite(credit)) return;
    double part = credit * share(rack);
    reserved += part;
    auto total = readField<double>(projects,0x168) + credit - part;
    memcpy(projects+0x168,&total,sizeof total);
}

// The production tick lists all Projects racks once. While it does, the same
// walk over the racks also credits the platform racks, which the list leaves out.
using ListRacks = void* (*)(char* projects, void* list);
static ListRacks listRacks;
static char* producing;
static float tickSeconds;

extern "C" void* collect(char* projects, void* list, float seconds, int paused) {
    producing = paused || !(seconds > 0) ? nullptr : projects;
    tickSeconds = seconds;
    auto result = listRacks(projects, list);
    producing = nullptr;
    return result;
}

extern "C" bool takesProjects(const char* rack) {
    if (producing && isPlatform(rack)) contribute(rack, producing, tickSeconds);
    return stockCheck(rack, 0x778);
}

// Cloud's list of racks it may use. Includes racks about to become platform racks.
extern "C" bool servesCloud(const char* rack) {
    return !isPlatform(rack) && rack[0x5d3] != PLATFORM_MODE && stockCheck(rack, 0x7a0);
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
extern "C" void* testCollect(char*,void*,float,int,char*);
extern "C" bool testProjects(const char*);
extern "C" bool testCloud(const char*);
extern "C" int64_t testPlatform(int64_t);
static char rack[0x710], projects[0x200], frame[0x100];
static int list, listed;
static void* fakeList(char* p, void* l) {
    assert(p==projects && l==&list);
    listed += testProjects(rack);
    return l;
}
static void tick(float seconds, int paused=0) {
    memset(frame,0,sizeof frame);
    assert(testCollect(projects,&list,seconds,paused,frame)==&list);
    assert(readField<int>(frame,0x9c)==0x80 && readField<int>(frame,0xa0)==-1 && !producing);
}
static double company() { return readField<double>(projects,0x168); }
static void clear() { reserved=spent=0; listed=0; memset(projects,0,sizeof projects); }
int main() {
    wchar_t label[32];
    const wchar_t* ptr = label;
    RackCheck table[0x100]{};
    const RackCheck* vtable = table;
    table[0x778/8] = [](const char* r) { return r[0x5d2]==0; };
    table[0x7a0/8] = [](const char* r) { return r[1+0x700]==0; };
    listRacks = fakeList;
    memcpy(rack,&vtable,sizeof vtable);
    memcpy(rack+0x3b0,&ptr,sizeof ptr);
    rack[0x3b8]=11; rack[0x4b0]=1; rack[0x5d2]=rack[0x5d3]=3;
    auto rate=[](float n) { memcpy(rack+0x554,&n,sizeof n); };
    rate(100);
    for(int pct=0;pct<=100;++pct) {
        swprintf(label,32,pct%2?L"[AI:%03d%%] ":L"[AI %03d%%] ",pct);
        clear();
        for(int i=0;i<8;++i) tick(0.125f);
        assert(std::abs(reserved-pct)<1e-10 && std::abs(company()+reserved-100)<1e-10 && !listed);
        testPlatform(17);testPlatform(100);
        assert(testPlatform(1)==0 && std::abs(spent+reserved-pct)<1e-10);
    }
    clear();
    auto nothing=[] { return reserved==0 && company()==0; };
    tick(1,1); assert(nothing());                       // paused by the game
    tick(0); assert(nothing());
    testProjects(rack); assert(nothing());              // other users of the rack list
    rack[0x4b0]=0; tick(1); rack[0x4b0]=1; assert(nothing());
    rack[0x5d0]=1; tick(1); rack[0x5d0]=0; assert(nothing());
    rate(0); tick(1); rate(INFINITY); tick(1); rate(NAN); tick(1); rate(-5); tick(1); assert(nothing());
    rate(100);
    for(char mode=0;mode<3;++mode) { rack[0x5d2]=rack[0x5d3]=mode; tick(1); }
    assert(nothing() && listed==1);                     // stock modes stay with the game
    assert(testCloud(rack));
    rack[0x5d3]=3; assert(!testCloud(rack));
    rack[0x5d2]=3; assert(!testCloud(rack) && !testProjects(rack));
    rack[0x5d2]=rack[0x5d3]=0; rack[0x701]=1; assert(!testCloud(rack) && testProjects(rack));
    rack[0x701]=0; rack[0x5d2]=rack[0x5d3]=3;
    wcscpy_s(label,L"Renamed rack");
    rate(42); tick(1);
    assert(reserved==42 && company()==0);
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
extern "C" const unsigned char collectSite[25], platformSite[62], projectsSite[12], cloudSite[12];
static const unsigned char limit[1] = {PLATFORM_MODE};
// In the order of production.json.
static const struct { const unsigned char* code; int size; size_t address; } sites[] = {
    {collectSite, 25, 0x4DA3CDA}, {platformSite, 62, 0x4DA3816},
    {projectsSite, 12, 0x4D8FED6}, {cloudSite, 12, 0x4D460BE},
    {limit, 1, 0x4FB7F2B}, {limit, 1, 0x4FB806E}, {limit, 1, 0x4FA66A7}, {limit, 1, 0x4FC427E},
};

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
                           reinterpret_cast<LPCWSTR>(collectSite),&owner);
}

// Called through DCT.dll: one text in, one text out. nullptr means refused.
#define ENTRY(name) extern "C" __declspec(dllexport) const char* name(const char* text)
static bool supportedHost;

// The replacement byte strings for ModKit's patch entries, one per line.
ENTRY(ai_bind) {
    static const bool ok=supported();
    if(!ok) return nullptr;
    listRacks=reinterpret_cast<ListRacks>(reinterpret_cast<char*>(GetModuleHandleW(nullptr))+0x4D8FDF0);
    supportedHost=true;
    static char hex[(25+62+12+12+4)*3+1];
    char* out=hex;
    for(auto& site:sites)
        for(int i=0;i<site.size;++i) out+=snprintf(out,4,"%02X%c",site.code[i],i+1<site.size?' ':'\n');
    return hex;
}

// Check the live instructions, since a ModKit sync can also apply the
// unchanged on-disk templates before our mods_loaded handler runs.
static bool active() {
    auto image = reinterpret_cast<const unsigned char*>(GetModuleHandleW(nullptr));
    if(!image || !supportedHost) return false;
    for(auto& site:sites) if(memcmp(image+site.address,site.code,site.size)) return false;
    return true;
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
