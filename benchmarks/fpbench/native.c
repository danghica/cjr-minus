/* MPFR primitives used by the generated Cangjie FPCore kernels. */
#include <mpfr.h>
#include <stdlib.h>

typedef int (*unary)(mpfr_ptr, mpfr_srcptr, mpfr_rnd_t);
typedef int (*binary)(mpfr_ptr, mpfr_srcptr, mpfr_srcptr, mpfr_rnd_t);

static double unary_op(unary op, int width, double x)
{
    mpfr_t arg, out;
    mpfr_init2(arg, 53);
    mpfr_init2(out, width == 32 ? 24 : 53);
    mpfr_set_d(arg, x, MPFR_RNDN);
    const mpfr_exp_t emin = mpfr_get_emin(), emax = mpfr_get_emax();
    mpfr_set_emin(width == 32 ? -148 : -1073);
    mpfr_set_emax(width == 32 ? 128 : 1024);
    mpfr_subnormalize(out, op(out, arg, MPFR_RNDN), MPFR_RNDN);
    double result = mpfr_get_d(out, MPFR_RNDN);
    mpfr_set_emin(emin);
    mpfr_set_emax(emax);
    mpfr_clears(arg, out, (mpfr_ptr)0);
    return result;
}

static double binary_op(binary op, int width, double x, double y)
{
    mpfr_t a, b, out;
    mpfr_inits2(53, a, b, (mpfr_ptr)0);
    mpfr_init2(out, width == 32 ? 24 : 53);
    mpfr_set_d(a, x, MPFR_RNDN);
    mpfr_set_d(b, y, MPFR_RNDN);
    const mpfr_exp_t emin = mpfr_get_emin(), emax = mpfr_get_emax();
    mpfr_set_emin(width == 32 ? -148 : -1073);
    mpfr_set_emax(width == 32 ? 128 : 1024);
    mpfr_subnormalize(out, op(out, a, b, MPFR_RNDN), MPFR_RNDN);
    double result = mpfr_get_d(out, MPFR_RNDN);
    mpfr_set_emin(emin);
    mpfr_set_emax(emax);
    mpfr_clears(a, b, out, (mpfr_ptr)0);
    return result;
}

#define UNARY(name, op) \
    double fpbench_##name(int width, double x) { return unary_op(op, width, x); }
#define BINARY(name, op) \
    double fpbench_##name(int width, double x, double y) { return binary_op(op, width, x, y); }

UNARY(sqrt, mpfr_sqrt)
UNARY(log, mpfr_log)
UNARY(exp, mpfr_exp)
UNARY(exp2, mpfr_exp2)
UNARY(expm1, mpfr_expm1)
UNARY(log1p, mpfr_log1p)
UNARY(sin, mpfr_sin)
UNARY(cos, mpfr_cos)
UNARY(tan, mpfr_tan)
UNARY(atan, mpfr_atan)
UNARY(acos, mpfr_acos)
UNARY(tanh, mpfr_tanh)
UNARY(fabs, mpfr_abs)
BINARY(pow, mpfr_pow)
BINARY(atan2, mpfr_atan2)
BINARY(hypot, mpfr_hypot)
BINARY(fmin, mpfr_min)
BINARY(fmax, mpfr_max)
BINARY(copysign, mpfr_copysign)

/* The two arclength kernels use binary80 only as an accumulator. A
 * double plus an exact residual stores its 64-bit significand in this
 * exponent range. Check the range before passing the pair back. */
double fpbench_wide_add(double ah, double al, double bh, double bl, double *tail)
{
    mpfr_t a, b, out, residual;
    mpfr_inits2(128, a, b, residual, (mpfr_ptr)0);
    mpfr_init2(out, 64);
    mpfr_set_d(a, ah, MPFR_RNDN);
    mpfr_add_d(a, a, al, MPFR_RNDN);
    mpfr_set_d(b, bh, MPFR_RNDN);
    mpfr_add_d(b, b, bl, MPFR_RNDN);
    mpfr_add(out, a, b, MPFR_RNDN);
    double head = mpfr_get_d(out, MPFR_RNDN);
    if (!mpfr_number_p(out)) {
        *tail = 0;
    } else {
        mpfr_sub_d(residual, out, head, MPFR_RNDN);
        *tail = mpfr_get_d(residual, MPFR_RNDN);
        if (mpfr_cmp_d(residual, *tail) != 0)
            abort();
    }
    mpfr_clears(a, b, out, residual, (mpfr_ptr)0);
    return head;
}
