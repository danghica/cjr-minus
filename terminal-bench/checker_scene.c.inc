#include <math.h>
#include <stdio.h>

static double dot(double x, double y, double z)
{
    return (x + y + z) / sqrt(3.0);
}

static void pixel(double x, double y, int color[3])
{
    const double a = x*x + y*y + 1;
    const double b = 5 - 0.5*y;
    const double d = b*b - a*24.25;
    const double ground = y < 0 ? -1.5/y : INFINITY;
    const double hit = d >= 0 ? (b - sqrt(d))/a : INFINITY;
    if (hit < ground) {
        const double light = fmax(0, dot(x*hit, y*hit + 0.5, hit - 5));
        const double intensity = 255*(0.2 + 0.8*light);
        color[0] = intensity;
        color[1] = color[2] = intensity*0.2;
    } else if (isfinite(ground)) {
        const double sx = x*ground, sz = ground - 5;
        const double lamp = dot(sx, -1, sz);
        const int shade = lamp < 0 && lamp*lamp > sx*sx + sz*sz;
        const int odd = ((int)floor(sx) + (int)floor(ground)) & 1;
        color[0] = color[1] = color[2] = shade ? (odd ? 46 : 20) : (odd ? 152 : 67);
    } else {
        const double t = 0.5*(1 + y/sqrt(a));
        color[0] = 255*(1 - 0.5*t);
        color[1] = 255*(1 - 0.3*t);
        color[2] = 255;
    }
}

int main(void)
{
    FILE *out = fopen(OUTPUT,"wb");
    if (!out) return 1;
    fprintf(out,"P6\n%d %d\n255\n",WIDTH,HEIGHT);
    unsigned char row[WIDTH*3];
    for (int i = 0; i < HEIGHT; i++) {
        const double y = (HEIGHT - 2*i - 1.0)/HEIGHT;
        for (int j = 0; j < WIDTH; j++) {
            const double x = (2*j + 1.0 - WIDTH)/HEIGHT;
            int color[3];
            pixel(x,y,color);
            for (int k = 0; k < 3; k++) row[3*j+k] = color[k];
        }
        if (fwrite(row,sizeof row,1,out) != 1) return 1;
    }
    return fclose(out) != 0;
}
