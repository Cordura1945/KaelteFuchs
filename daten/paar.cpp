#include <string>
#include <cstdlib>
namespace CoolProp { void apply_simple_mixing_rule(const std::string&, const std::string&, const std::string&); void set_mixture_binary_pair_data(const std::string&, const std::string&, const std::string&, const double); std::string get_mixture_binary_pair_data(const std::string&, const std::string&, const std::string&); }
extern "C" int paar(const char* a, const char* b, const char* r) { try { CoolProp::apply_simple_mixing_rule(a, b, r); return 0; } catch (...) { return 1; } }
extern "C" int setze(const char* a, const char* b, const char* k, double v) { try { CoolProp::set_mixture_binary_pair_data(a, b, k, v); return 0; } catch (...) { return 1; } }
extern "C" double hole(const char* a, const char* b, const char* k) { try { return std::atof(CoolProp::get_mixture_binary_pair_data(a, b, k).c_str()); } catch (...) { return -1; } }
