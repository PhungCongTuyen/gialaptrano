// Mô phỏng vải (XPBD, nhiều bước con). vao.bin -> ra.bin
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
typedef float f; typedef struct{f x,y,z;}V;
static inline V S(V a,V b){return (V){a.x-b.x,a.y-b.y,a.z-b.z};} static inline V A(V a,V b){return (V){a.x+b.x,a.y+b.y,a.z+b.z};} static inline V M(V a,f s){return (V){a.x*s,a.y*s,a.z*s};} static inline f D(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
typedef struct{int n,ne,*e;f*l,*c;char*tr;V*x,*p,*v;f*gh;int*gan,*gan2;f day;}Vai; // tr=1: chỉ chống dãn
#define HN 65536
typedef struct{int n;V*p,*q;int*dau,*ke;f o;}Luoi;
static inline unsigned hs(int a,int b,int c){return ((unsigned)(a*73856093)^(unsigned)(b*19349663)^(unsigned)(c*83492791))&(HN-1);}
static void bam(Luoi*L){memset(L->dau,255,HN*4);for(int i=0;i<L->n;i++){unsigned h=hs(floorf(L->p[i].x/L->o),floorf(L->p[i].y/L->o),floorf(L->p[i].z/L->o));L->ke[i]=L->dau[h];L->dau[h]=i;}}
static int gan(Luoi*L,V x,f mx){int a=floorf(x.x/L->o),b=floorf(x.y/L->o),c=floorf(x.z/L->o),k=-1;f t=mx*mx;for(int i=-1;i<2;i++)for(int j=-1;j<2;j++)for(int m=-1;m<2;m++)for(int q=L->dau[hs(a+i,b+j,c+m)];q>=0;q=L->ke[q]){V d=S(x,L->p[q]);f r=D(d,d);if(r<t){t=r;k=q;}}return k;}
static void*rd(FILE*g,size_t n,size_t s){void*p=malloc(n*s+8);if(fread(p,s,n,g)!=n){fprintf(stderr,"thieu\n");exit(1);}return p;}
static Vai doc(FILE*g){Vai v;fread(&v.n,4,1,g);fread(&v.ne,4,1,g);fread(&v.day,4,1,g);v.e=rd(g,v.ne*2,4);v.l=rd(g,v.ne,4);v.c=rd(g,v.ne,4);v.tr=rd(g,v.ne,1);v.gh=rd(g,v.n,4);v.x=calloc(v.n,12);v.p=calloc(v.n,12);v.v=calloc(v.n,12);v.gan=malloc(v.n*4);v.gan2=malloc(v.n*4);return v;}
static inline void va(V*x,V p,V n,V xp,f day,f ms,f xa){V d=S(*x,p);f s=D(d,n);if(s<day){V t=S(d,M(n,s));if(D(t,t)>xa*xa)return;f sau=day-s;if(sau>.03f)sau=.03f;*x=A(*x,M(n,sau));V u=S(*x,xp);V ut=S(u,M(n,D(u,n)));f l=sqrtf(D(ut,ut))+1e-9f,k=fminf(1,ms*sau/l);*x=S(*x,M(ut,k));}}
int main(int c,char**v){
 FILE*g=fopen(v[1],"rb");Vai q[2];q[0]=doc(g);q[1]=doc(g);int nb;fread(&nb,4,1,g);char*mask=rd(g,nb,1);int nk;fread(&nk,4,1,g);
 V*GO[2];GO[0]=rd(g,(size_t)nk*q[0].n,12);GO[1]=rd(g,(size_t)nk*q[1].n,12);V*B=rd(g,(size_t)nk*nb,12),*N=rd(g,(size_t)nk*nb,12);f*hop=rd(g,8,4);int yen;fread(&yen,4,1,g);fclose(g);
 Luoi L={nb,malloc(nb*12),malloc(nb*12),malloc(HN*4),malloc(nb*4),.03f},Q={q[0].n,q[0].x,malloc(q[0].n*12),malloc(HN*4),malloc(q[0].n*4),.02f};int nf=*(int*)&hop[7];int*Fq=0;
 g=fopen(v[2],"rb");fread(&nf,4,1,g);Fq=rd(g,nf*3,4);fclose(g);
 for(int k=0;k<2;k++)memcpy(q[k].x,GO[k],q[k].n*12);
 int SB=12;f h=1.f/60/SB;int tong=nk-1+yen;
 for(int t=1;t<=tong;t++){int k1=t<nk?t:nk-1,k0=t<nk?t-1:nk-1;
  if(t<nk)for(int j=0;j<2;j++)for(int i=0;i<q[j].n;i++){V d=S(GO[j][(size_t)k1*q[j].n+i],GO[j][(size_t)k0*q[j].n+i]);q[j].x[i]=A(q[j].x[i],d);}
  for(int i=0;i<nb;i++){L.p[i]=mask[i]?B[(size_t)k1*nb+i]:(V){50+i,50,50};L.q[i]=N[(size_t)k1*nb+i];}
  bam(&L);
  f damp=t<nk+20?.90f:(t<tong-25?.985f:.93f);
  for(int s=0;s<SB;s++){
   for(int j=0;j<2;j++){Vai*w=&q[j];V*gg=GO[j]+(size_t)k1*w->n;
    for(int i=0;i<w->n;i++){w->p[i]=w->x[i];w->v[i].y-=9.8f*h;w->x[i]=A(w->x[i],M(w->v[i],h));}
    f ih=1/(h*h);
    for(int r=0;r<2;r++)for(int e=0;e<w->ne;e++){int a=w->e[e*2],b=w->e[e*2+1];V d=S(w->x[b],w->x[a]);f l=sqrtf(D(d,d))+1e-9f,C=l-w->l[e];if(w->tr[e]&&C<0)continue;f z=C/(l*(2+w->c[e]*ih));d=M(d,z);w->x[a]=A(w->x[a],d);w->x[b]=S(w->x[b],d);}
    for(int i=0;i<w->n;i++)if(w->gh[i]>0)w->x[i]=A(w->x[i],M(S(gg[i],w->x[i]),w->gh[i]));
    if(s%4==0){if(j==1){memset(Q.q,0,Q.n*12);for(int e=0;e<nf;e++){V a=Q.p[Fq[e*3]],b=S(Q.p[Fq[e*3+1]],a),z=S(Q.p[Fq[e*3+2]],a);V n={b.y*z.z-b.z*z.y,b.z*z.x-b.x*z.z,b.x*z.y-b.y*z.x};for(int m=0;m<3;m++)Q.q[Fq[e*3+m]]=A(Q.q[Fq[e*3+m]],n);}for(int i=0;i<Q.n;i++){f l=sqrtf(D(Q.q[i],Q.q[i]))+1e-12f;Q.q[i]=M(Q.q[i],1/l);}bam(&Q);}
      for(int i=0;i<w->n;i++){w->gan[i]=gan(&L,w->x[i],.03f);w->gan2[i]=j?gan(&Q,w->x[i],.02f):-1;}}
    for(int i=0;i<w->n;i++){int k=w->gan[i];
     if(j&&w->gan2[i]>=0)va(&w->x[i],Q.p[w->gan2[i]],Q.q[w->gan2[i]],w->p[i],.0030f,.5f,.018f);
     if(k>=0)va(&w->x[i],L.p[k],L.q[k],w->p[i],w->day,.45f,.03f);
     if(hop[0]>0){V z=w->x[i];f a=hop[1],cs=cosf(a),sn=sinf(a),dx=z.x-hop[2],dz=z.z-hop[4],u=cs*dx-sn*dz,o=sn*dx+cs*dz,y=hop[3]-z.y;f H=hop[5];if(fabsf(u)<H&&fabsf(o)<H&&y>0&&y<.03f){z.y+=y>.01f?.01f:y;w->x[i]=z;}}
     if(w->x[i].y<.004f)w->x[i].y=.004f;
     V vv=M(S(w->x[i],w->p[i]),1/h);f l=sqrtf(D(vv,vv));if(l>2.5f)vv=M(vv,2.5f/l);w->v[i]=M(vv,powf(damp,1.f/SB*2));}
   }}}
 g=fopen(v[3],"wb");for(int j=0;j<2;j++)fwrite(q[j].x,12,q[j].n,g);fclose(g);return 0;}
