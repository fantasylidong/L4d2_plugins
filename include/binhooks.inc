#if defined _binhooks_included
 #endinput
#endif
#define _binhooks_included

#include <binhooks/binhooks_HUD>
#include <binhooks/binhooks_Special>
#include <binhooks/binhooks_Other>

public SharedExtension __ext_binhooks =
{
    name = "binhooks",
    file = "binhooks.ext",
#if defined AUTOLOAD_EXTENSIONS
    autoload = 1,
#else
    autoload = 0,
#endif
#if defined REQUIRE_EXTENSIONS
    required = 1,
#else
    required = 0,
#endif
};
