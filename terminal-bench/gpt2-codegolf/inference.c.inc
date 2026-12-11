#include <ctype.h>
#include <float.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>

#define D 768
#define N 50257
#define T 1024
#define H 131072
static const float *weights;
static char *tokens[N];
static int dictionary[H], pairs[H], left[N], right[N], bytes[256], inverse[512];
static float cache[12][T][2*D];
static float x[D], normal[D], qkv[3*D], mix[D], ff[4*D], scores[T];
static int step;

static int dictionarySlot(const char *s)
{
    unsigned h=0;
    for(const unsigned char *p=(const unsigned char*)s;*p;p++) h=h*127+*p;
    h%=H;
    while(dictionary[h] && strcmp(tokens[dictionary[h]-1],s)) h=(h+1)%H;
    return h;
}
static int pairSlot(int a,int b)
{
    unsigned h=((unsigned)a*100003u+b)%H;
    while(pairs[h] && (left[pairs[h]]!=a || right[pairs[h]]!=b)) h=(h+1)%H;
    return h;
}
static void add(int id,const char *s)
{
    tokens[id]=strdup(s);
    dictionary[dictionarySlot(s)]=id+1;
}
static int vocabulary(const char *path)
{
    FILE *f=fopen(path,"r"); if(!f) return 0;
    int i=0,high=256;
    for(int pass=0;pass<2;pass++) for(int b=0;b<256;b++) {
        int visible=(b>=33&&b<=126)||(b>=161&&b<=172)||b>=174;
        if(visible!=(pass==0)) continue;
        int u=visible?b:high++;
        char s[3]={0};
        if(u<128) s[0]=u; else s[0]=0xc0|(u>>6),s[1]=0x80|(u&63);
        bytes[b]=i; inverse[u]=b; add(i++,s);
    }
    char a[512],b[512],both[1024]; if(!fgets(both,sizeof both,f)) return 0;
    for(;i<N-1;i++) {
        if(fscanf(f,"%511s%511s",a,b)!=2) return 0;
        int u=dictionary[dictionarySlot(a)]-1,v=dictionary[dictionarySlot(b)]-1;
        if(u<0||v<0) return 0;
        left[i]=u; right[i]=v; pairs[pairSlot(u,v)]=i;
        strcpy(both,a); strcat(both,b); add(i,both);
    }
    fclose(f); return 1;
}
static int category(int c)
{
    return isalpha(c)||c>=128?1:isdigit(c)?2:isspace(c)?0:3;
}
static int tokenize(const unsigned char *p,int *ids)
{
    int n=0,chunk[T];
    while(*p) {
        const unsigned char *q=p;
        if(*q==39 && (q[1]=='s'||q[1]=='t'||q[1]=='m'||q[1]=='d')) q+=2;
        else if(*q==39 && (!strncmp((char*)q+1,"re",2)||!strncmp((char*)q+1,"ve",2)||!strncmp((char*)q+1,"ll",2))) q+=3;
        else {
            if(*q==' '&&q[1]&&category(q[1])) q++;
            int c=category(*q++);
            while(*q&&category(*q)==c) q++;
            if(!c&&*q&&q-p>1) q--;
        }
        int k=q-p;
        if(k>T) return -1;
        for(int i=0;i<k;i++) chunk[i]=bytes[p[i]];
        for(;;) {
            int rank=N,at=-1;
            for(int i=0;i+1<k;i++) {
                int v=pairs[pairSlot(chunk[i],chunk[i+1])];
                if(v&&v<rank) rank=v,at=i;
            }
            if(at<0) break;
            chunk[at]=rank;
            memmove(chunk+at+1,chunk+at+2,(--k-at-1)*sizeof(int));
        }
        if(n+k>T-20) return -1;
        memcpy(ids+n,chunk,k*sizeof(int)); n+=k; p=q;
    }
    return n;
}
static void norm(const float *bias)
{
    float m=0,v=0;
    for(int i=0;i<D;i++) m+=x[i];
    m/=D;
    for(int i=0;i<D;i++) { float a=x[i]-m; v+=a*a; }
    v=1/sqrtf(v/D+1e-5f);
    for(int i=0;i<D;i++) normal[i]=(x[i]-m)*v*bias[D+i]+bias[i];
}
static void affine(const float *in,const float *b,int m,int n,float *out)
{
    memcpy(out,b,n*sizeof(float));
    for(int j=0;j<m;j++) for(int i=0;i<n;i++) out[i]+=in[j]*b[n+j*n+i];
}
static void consume(int token)
{
    for(int i=0;i<D;i++) x[i]=weights[85842432+token*D+i]+weights[85056000+step*D+i];
    for(int l=0;l<12;l++) {
        const float *p=weights+(l<2?l:l<10?l+2:l-8)*7087872;
        norm(p+2362368); affine(normal,p,D,3*D,qkv);
        memcpy(cache[l][step],qkv+D,2*D*sizeof(float));
        for(int h=0;h<D;h+=64) {
            float max=-FLT_MAX,sum=0;
            for(int j=0;j<=step;j++) {
                float s=0;
                for(int k=h;k<h+64;k++) s+=qkv[k]*cache[l][j][k];
                scores[j]=s/8; max=fmaxf(max,scores[j]);
            }
            for(int j=0;j<=step;j++) sum+=scores[j]=expf(scores[j]-max);
            for(int k=h;k<h+64;k++) {
                float s=0;
                for(int j=0;j<=step;j++) s+=scores[j]*cache[l][j][D+k];
                mix[k]=s/sum;
            }
        }
        affine(mix,p+1771776,D,D,normal);
        for(int i=0;i<D;i++) x[i]+=normal[i];
        norm(p+2363904); affine(normal,p+2365440,D,4*D,ff);
        for(int i=0;i<4*D;i++) { float a=ff[i]; ff[i]=.5f*a*(1+tanhf(.79788456f*(a+.044715f*a*a*a))); }
        affine(ff,p+4727808,4*D,D,normal);
        for(int i=0;i<D;i++) x[i]+=normal[i];
    }
    step++;
}
int main(int argc,char **argv)
{
    if(argc!=4||!vocabulary(argv[2])) return 1;
    size_t size=497759232;
    int fd=open(argv[1],O_RDONLY);
    if(fd<0||lseek(fd,0,SEEK_END)!=(off_t)size) return 1;
    weights=mmap(0,size,PROT_READ,MAP_PRIVATE,fd,0); close(fd);
    if(weights==MAP_FAILED) return 1;
    int ids[T],count=tokenize((unsigned char*)argv[3],ids);
    if(count<0) return 1;
    if(!count) consume(N-1);
    for(int j=0;j<count;j++) consume(ids[j]);
    fputs(argv[3],stdout);
    for(int j=0;j<20;j++) {
        norm(weights+85054464);
        int id=0; float best=-FLT_MAX;
        for(int t=0;t<N;t++) {
            float score=0;
            for(int i=0;i<D;i++) score+=normal[i]*weights[85842432+t*D+i];
            if(score>best) best=score,id=t;
        }
        if(id==N-1) fputs("<|endoftext|>",stdout);
        else for(const unsigned char *p=(unsigned char*)tokens[id];*p;) {
            int c=*p++;
            if(c>=192) { c=(c&31)*64+(*p&63); p++; }
            putchar(inverse[c]);
        }
        if(j!=19) consume(id);
    }
    return ferror(stdout)!=0;
}
