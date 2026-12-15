#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>

// The platform lives on what its racks produce right now. Output nobody uses is lost.
static double output;     // tokens per second of all platform racks in the last tick
static double available;  // at most one second of output, see collect()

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

// All output of a platform rack goes to the platform, nothing to the company.
// The same conditions as for a Projects rack: powered, not broken, has output.
static void contribute(const char* rack) {
    if (!rack[0x4b0] || rack[0x5d0]) return;
    double rate = readField<float>(rack, 0x554);
    if (rate > 0 && std::isfinite(rate)) output += rate;
}

// The production tick lists all Projects racks once. While it does, the same
// walk over the racks also credits the platform racks, which the list leaves out.
using ListRacks = void* (*)(char* projects, void* list);
static ListRacks listRacks;
static bool producing;

// The game lets the player set how many tokens per second the platform may use, and
// keeps no more users than that. Its limit counts Projects racks only. Platform racks
// decide this now, so the setting always follows their output.
static void setCapacity(const char* projects) {
    auto state = readField<const char*>(projects, 0xa8);
    auto platform = state ? readField<char*>(state, 0x3c8) : nullptr;
    if (!platform || !platform[0xd0]) return;  // not founded yet
    auto capacity = float(output);
    memcpy(platform+0xe8,&capacity,sizeof capacity);
}

extern "C" void* collect(char* projects, void* list, float seconds, int paused) {
    if (paused || !(seconds > 0) || !std::isfinite(seconds)) return listRacks(projects, list);
    output = 0;
    producing = true;
    auto result = listRacks(projects, list);
    producing = false;
    // The game serves customers right after this, in whole tokens. Without one second
    // of slack, short ticks and slow racks would be rounded down to nothing.
    double most = output > 0 ? std::max(1.0, output * std::max(1.0f, seconds)) : 0;
    available = std::min(available + output * seconds, most);
    setCapacity(projects);
    return result;
}

extern "C" bool takesProjects(const char* rack) {
    if (producing && isPlatform(rack)) contribute(rack);
    return stockCheck(rack, 0x778);
}

// Cloud's list of racks it may use. Includes racks about to become platform racks.
extern "C" bool servesCloud(const char* rack) {
    return !isPlatform(rack) && rack[0x5d3] != PLATFORM_MODE && stockCheck(rack, 0x7a0);
}

extern "C" int64_t serve(int64_t requested) {
    if (requested <= 0 || available < 1) return 0;
    auto paid = available >= double(requested) ? requested : int64_t(available);
    available -= double(paid);
    return paid;
}

// The mode selectors of a rack and of a group. Layouts of this build: one option has 0x60 bytes.
struct OptionList { char* data; int32_t count, capacity; };
static const int OPTION = 0x60;
static void (*fillOption)(char* option);  // name, icon and colour, through the game's own functions

// Hands the selector a fourth option. It copies the list, so the first three are only borrowed.
extern "C" void addOption(OptionList* list) {
    alignas(16) static char options[4*OPTION];
    static bool filled;
    if (list->count != PLATFORM_MODE) return;
    memcpy(options, list->data, 3*OPTION);
    auto own = options + 3*OPTION;
    if (!filled) { fillOption(own); filled = true; }
    if (!readField<uint64_t>(own, 0x10)) memcpy(own+0x10, options+0x10, 8);  // no icon: use the first one
    *list = {options, 4, 4};
}

// The game serves the platform with its best own model. The player can pick another one,
// the starter model included. Layouts of this build: Id 0, Tier 0x20, Quality 0x34, size 0x78.
static int chosenModel = -1;  // -1: the best one
extern "C" const char* chooseModel(const char* model, const char* end) {
    const char *best = nullptr, *chosen = nullptr;
    for (; model != end; model += 0x78) {
        if (chosenModel >= 0 && readField<int>(model, 0) == chosenModel) chosen = model;
        if (readField<int>(model, 0x20) > 0 &&
            (!best || readField<float>(model, 0x34) > readField<float>(best, 0x34))) best = model;
    }
    return best && chosen ? chosen : best;  // without an own model there is no platform
}

// The screen on top of a rack labels every mode other than Projects and Mining as Cloud.
// For a running platform rack the game now jumps here, and gets its own label.
// Afterwards it leaves through screenExit, or takes its own branch to screenStock.
static void (*fillBadgeImpl)(char* badge);
extern "C" { void* screenStock; void* screenExit; }
extern "C" void fillBadge(char* badge) { fillBadgeImpl(badge); }

#ifdef ACCOUNTING_TEST
#undef NDEBUG
#include <cassert>
extern "C" void* testCollect(char*,void*,float,int,char*);
extern "C" bool testProjects(const char*);
extern "C" bool testCloud(const char*);
extern "C" int64_t testPlatform(int64_t);
extern "C" void testOptions(OptionList*, const void* selector, OptionList* out);
extern "C" void testRackOptions(OptionList*, int selected, OptionList* out);
extern "C" void testCount(const char* rack, int* group);
extern "C" int testSelected(int selected, const int* group);
extern "C" const char* testModel(const char* model, const char* end);
extern "C" int testScreen(const char* rack, char* badge);
static int mixedCalls;
static void* fakeMixed(void* out) { ++mixedCalls; return out; }
extern "C" { void* (*mixedText)(void*) = fakeMixed; }
static void groupSelector() {
    static char three[3*OPTION];
    for(int i=0;i<3*OPTION;++i) three[i]=char(i);
    fillOption = [](char* o) { memset(o,0x7a,OPTION); memset(o+0x10,0,8); };
    OptionList in{three,3,4}, out{};
    testOptions(&in,&in,&out);
    assert(out.count==4 && out.capacity==4 && !memcmp(out.data,three,sizeof three));
    assert(out.data[3*OPTION]==0x7a && !memcmp(out.data+3*OPTION+0x10,three+0x10,8));
    in.count=2; testOptions(&in,&in,&out); assert(out.data==three && out.count==2);
    in={three,3,3};
    for(int mode=0;mode<4;++mode) {
        out={}; testRackOptions(&in,mode,&out);
        assert(out.count==4 && out.capacity==4 && !memcmp(out.data,three,sizeof three) && out.data[3*OPTION]==0x7a);
    }
    char r[0x710]{}; int group[0x20]{};
    for(char mode=0;mode<4;++mode) { r[0x5d2]=mode; r[0x5d3]=char(3-mode); testCount(r,group); }
    for(int i=0;i<0x20;++i) assert(group[i]==(i>=2 && i<8));  // one per stock mode, mode 3 nowhere
    int cloud[0x20]{}, ai[0x20]{};
    cloud[7]=1;
    assert(testSelected(2,cloud)==2 && !mixedCalls);
    assert(testSelected(-1,cloud)==-5 && mixedCalls==1);      // Cloud and AI Platform: mixed
    assert(testSelected(-1,ai)==3 && mixedCalls==1);          // only AI Platform
}
static void modelChoice() {
    char m[4][0x78]{};
    auto add=[&](int i,int tier,float quality) { memcpy(m[i],&i,4); memcpy(m[i]+0x20,&tier,4); memcpy(m[i]+0x34,&quality,4); };
    add(0,0,9); add(1,1,1.2f); add(2,2,1.5f); add(3,2,1.5f);
    assert(testModel(m[0],m[4])==m[2]);                  // the starter never wins by itself, the first of equals does
    for (int i=0;i<4;++i) { chosenModel=i; assert(testModel(m[0],m[4])==m[i]); }
    assert(testModel(m[0],m[3])==m[2]);                  // the chosen model is gone
    chosenModel=0; assert(!testModel(m[0],m[1]) && !testModel(m[0],m[0]));
    chosenModel=-1;
}
static char rack[0x710], projects[0x200], frame[0x100], state[0x400], platform[0x100];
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
static void clear() { output=available=0; listed=0; memset(projects,0,sizeof projects);
    const char *s=state, *p=platform;
    memcpy(projects+0xa8,&s,sizeof s); memcpy(state+0x3c8,&p,sizeof p);
}
static float capacity() { return readField<float>(platform,0xe8); }
int main() {
    groupSelector();
    modelChoice();
    RackCheck table[0x100]{};
    const RackCheck* vtable = table;
    table[0x778/8] = [](const char* r) { return r[0x5d2]==0; };
    table[0x7a0/8] = [](const char* r) { return r[1+0x700]==0; };
    listRacks = fakeList;
    memcpy(rack,&vtable,sizeof vtable);
    rack[0x4b0]=1; rack[0x5d2]=rack[0x5d3]=3;
    auto rate=[](float n) { memcpy(rack+0x554,&n,sizeof n); };
    rate(100);
    clear();
    // The capacity follows the racks once the platform is founded.
    tick(1); assert(capacity()==0);
    platform[0xd0]=1; tick(1); assert(capacity()==100);
    rate(60); tick(1,1); assert(capacity()==100);       // not while paused
    tick(1); assert(capacity()==60);
    rack[0x4b0]=0; tick(1); rack[0x4b0]=1; assert(capacity()==0);
    memset(state,0,sizeof state); tick(1);              // no platform, no game state
    memset(projects,0,sizeof projects); tick(1); assert(capacity()==0);
    rate(100); clear();
    auto near=[](double a,double b) { return std::abs(a-b)<1e-9; };
    // Enough output: every request is paid in the same tick.
    for(int i=0;i<80;++i) { tick(0.125f); assert(testPlatform(12)==12); }
    assert(output==100 && company()==0 && !listed);
    // Too little output: the platform gets what the racks produce, not more.
    clear();
    int64_t paid=0;
    for(int i=0;i<80;++i) { tick(0.125f); paid+=testPlatform(1000); }
    assert(paid==1000 && testPlatform(1)==0);
    // No customers for a long time: nothing piles up beyond one second.
    for(int i=0;i<10000;++i) tick(0.125f);
    assert(near(available,100) && testPlatform(1000)==100 && testPlatform(1)==0);
    tick(5); assert(near(available,500));               // one long tick counts in full
    tick(0.125f); assert(near(available,100));
    // A slow rack in short ticks still serves its whole tokens.
    clear(); rate(10); paid=0;
    for(int i=0;i<6400;++i) { tick(0.015625f); if(i%8==7) paid+=testPlatform(1); }
    assert(paid==800);
    rate(0.25f); clear();
    for(int i=0;i<40;++i) tick(0.125f);
    assert(testPlatform(5)==1);
    rate(100); tick(1); tick(1,1); tick(0); assert(near(available,100));  // pause keeps it as it is
    tick(NAN); tick(INFINITY); assert(near(available,100));
    rack[0x5d2]=rack[0x5d3]=1; tick(0.125f); rack[0x5d2]=rack[0x5d3]=3;
    assert(available==0 && output==0 && testPlatform(1)==0);  // no platform rack, no tokens
    clear();
    auto nothing=[] { return available==0 && output==0 && company()==0; };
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
    rate(42); tick(1);
    assert(output==42 && available==42 && company()==0);
    assert(testPlatform(0)==0 && testPlatform(-5)==0);
    assert(testPlatform(15)==15 && testPlatform(100)==27 && testPlatform(1)==0);

    // Rack screen: 0 the game's Cloud or Mining label, 1 the game's other branch, 2 the platform label.
    static char screenRack[0x600], badge[0x40];
    fillBadgeImpl=[](char* b) { b[0]='P'; };
    screenRack[0x548]=3; screenRack[0x5d2]=3; assert(testScreen(screenRack,badge)==1 && !badge[0]);
    screenRack[0x548]=4;
    for(char mode=0;mode<3;++mode) { screenRack[0x5d2]=mode; assert(testScreen(screenRack,badge)==0 && !badge[0]); }
    screenRack[0x5d2]=3; assert(testScreen(screenRack,badge)==2 && badge[0]=='P');
}
#else
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <bcrypt.h>
#pragma comment(lib,"bcrypt.lib")
extern "C" const unsigned char collectSite[25], platformSite[62], projectsSite[12], cloudSite[12],
    optionsSite[13], countSite[53], selectedSite[15], rackOptionsSite[28], modelSite[39], screenSite[13];
extern "C" { void* (*mixedText)(void*); }
static const unsigned char limit[1] = {PLATFORM_MODE}, never[2] = {0x90, 0x90};
// In the order of production.json.
static const struct { const unsigned char* code; int size; size_t address; } sites[] = {
    {collectSite, 25, 0x4DAA46A}, {platformSite, 62, 0x4DA9FA6},
    {projectsSite, 12, 0x4D95EC6}, {cloudSite, 12, 0x4D58E27},
    {limit, 1, 0x4FD509B}, {limit, 1, 0x4FD51DE}, {limit, 1, 0x4FC32F7}, {limit, 1, 0x4FE186E},
    {optionsSite, 13, 0x528CBEB}, {countSite, 53, 0x52B9326}, {selectedSite, 15, 0x5291BCD}, {limit, 1, 0x52B998E},
    {rackOptionsSite, 28, 0x5355E5A}, {limit, 1, 0x5338BF0}, {never, 2, 0x53461D5},
    {modelSite, 39, 0x4D994BB}, {limit, 1, 0x4D37D1F},
    {screenSite, 13, 0x532DF98},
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
    const unsigned char build[] = {0xe0,0x34,0x39,0xe4,0x7a,0xdd,0x15,0xc2,0x3a,0x7c,0x66,0x9f,0xc2,0x20,0x15,0xb0,0xc3,0x86,0xbb,0x52,0x9e,0xe0,0xed,0x95,0x0a,0xf2,0x70,0x52,0x96,0x71,0x91,0x01};
    HMODULE owner;
    return status==0 && !memcmp(hash,build,32) &&
        GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,
                           reinterpret_cast<LPCWSTR>(collectSite),&owner);
}

template<class F> static F game(size_t address) {
    return reinterpret_cast<F>(reinterpret_cast<char*>(GetModuleHandleW(nullptr)) + address);
}
static void platformOption(char* option) {
    auto text = game<void* (*)(char*, const wchar_t*, const wchar_t*, const wchar_t*)>(0x12FE410);
    auto empty = game<void* (*)(char*)>(0x12F3500);
    memset(option, 0, OPTION);
    text(option, L"DCTAIPlatform", L"ModePlatform", L"AI Platform");
    uint64_t name = 0;
    game<void* (*)(uint64_t*, const wchar_t*)>(0x1411FD0)(&name, L"Platform");
    game<void* (*)(void*, char*, uint64_t)>(0x54284E0)(game<void* (*)()>(0x542AD90)(), option+0x10, name);
    const float colour[] = {0.05f, 0.45f, 1, 1};
    memcpy(option+0x18, colour, sizeof colour);
    empty(option+0x28);   // short name
    option[0x38] = 1;     // enabled
    empty(option+0x40);   // reason when disabled
}
// The label of the rack screen: text 0, icon 0x10, colour 0x18. Layouts of this build.
static void platformBadge(char* badge) {
    auto text = game<void* (*)(char*, const wchar_t*, const wchar_t*, const wchar_t*)>(0x12FE410);
    alignas(16) char label[16] = {};
    text(label, L"DCTAIPlatform", L"StatusPlatform", L"AI PLATFORM");
    game<void* (*)(char*, char*)>(0x12F60F0)(badge, label);  // takes the text, frees the old one
    static uint64_t icon;
    static bool looked;
    if (!looked) {
        uint64_t name = 0;
        game<void* (*)(uint64_t*, const wchar_t*)>(0x1411FD0)(&name, L"Platform");
        game<void* (*)(void*, uint64_t*, uint64_t)>(0x54284E0)(game<void* (*)()>(0x542AD90)(), &icon, name);
        looked = true;
    }
    if (icon) memcpy(badge+0x10, &icon, sizeof icon);
    else game<void* (*)(uint64_t*, int)>(0x4D5C780)(reinterpret_cast<uint64_t*>(badge+0x10), 0);
    const float colour[] = {0.05f, 0.45f, 1, 1};
    memcpy(badge+0x18, colour, sizeof colour);
}

// Called through DCT.dll: one text in, one text out. nullptr means refused.
#define ENTRY(name) extern "C" __declspec(dllexport) const char* name(const char* text)
static bool supportedHost;

// The replacement byte strings for ModKit's patch entries, one per line.
ENTRY(ai_bind) {
    static const bool ok=supported();
    if(!ok) return nullptr;
    listRacks=game<ListRacks>(0x4D95DE0);
    mixedText=game<void* (*)(void*)>(0x533CF80);
    fillOption=platformOption;
    fillBadgeImpl=platformBadge;
    screenStock=game<void*>(0x532E116);
    screenExit=game<void*>(0x532E222);
    supportedHost=true;
    static char hex[(25+62+12+12+4+13+53+15+1+28+1+2+39+1+13)*3+1];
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
// "<live 0|1> <output per second>"
ENTRY(ai_state) {
    static char out[96];
    snprintf(out,sizeof out,"%d %.3f",active(),output);
    return out;
}
ENTRY(ai_reset) { output=available=0; chosenModel=-1; return ""; }
// The id of the model the platform runs on, -1 for the best one.
ENTRY(ai_model) {
    char* end;
    auto id=text ? strtol(text,&end,10) : -2;
    if(id<-1 || id>1000000 || end==text || *end) return nullptr;
    chosenModel=int(id);
    return "";
}
#endif
