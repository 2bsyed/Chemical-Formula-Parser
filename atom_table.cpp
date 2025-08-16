// C++ periodic table with C wrapper for use from C parser
#include <map>
#include <string>
extern "C" {
    double atomic_mass(const char *sym);
}

static std::map<std::string, double> atomic = {
    {"H", 1.008}, {"HE", 4.0026}, {"LI", 6.94}, {"BE", 9.0122},
    {"B", 10.81}, {"C", 12.011}, {"N", 14.007}, {"O", 15.999},
    {"F", 18.998}, {"NE", 20.180}, {"NA", 22.990}, {"MG", 24.305},
    {"AL", 26.982}, {"SI", 28.085}, {"P", 30.974}, {"S", 32.06},
    {"CL", 35.45}, {"AR", 39.948}, {"K", 39.098}, {"CA", 40.078}
};

extern "C" double atomic_mass(const char *sym) {
    if (!sym) return -1.0;
    std::string s(sym);
    auto it = atomic.find(s);
    if (it == atomic.end()) return -1.0;
    return it->second;
}
