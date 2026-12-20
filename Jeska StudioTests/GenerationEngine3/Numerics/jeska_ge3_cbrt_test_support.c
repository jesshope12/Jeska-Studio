//
//  jeska_ge3_cbrt_test_support.c
//  Jeska StudioTests
//

#include "jeska_ge3_cbrt_refs.h"

#include <fenv.h>

int jeska_ge3_test_fegetround(void)
{
    return fegetround();
}

int jeska_ge3_test_fesetround(int mode)
{
    return fesetround(mode);
}

int jeska_ge3_test_fe_tonearest(void)
{
    return FE_TONEAREST;
}

int jeska_ge3_test_fe_upward(void)
{
    return FE_UPWARD;
}

int jeska_ge3_test_fe_downward(void)
{
    return FE_DOWNWARD;
}

int jeska_ge3_test_fe_towardzero(void)
{
    return FE_TOWARDZERO;
}
