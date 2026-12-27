from chuanbi import *
import subprocess,os
CHA={}
x={k['name']:k for k in j['nodes'] if 'name' in k}
for k in j['nodes']:
    for c in k.get('children',[]): CHA[j['nodes'][c]['name']]=k['name']
IX={t:i for i,t in enumerate(TEN)}
def ns(F): return canh(F)
def doi_dien(F):          # hai đỉnh đối diện qua mỗi cạnh
    e=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); o=np.concatenate([F[:,2],F[:,0],F[:,1]]); s=np.sort(e,1); k=np.lexsort((s[:,1],s[:,0])); s=s[k]; o=o[k]; t=np.where((s[1:]==s[:-1]).all(1))[0]; return np.stack([o[t],o[t+1]],1)
class Do:
    def __init__(s,ten,no,cung,uon):
        N,d,P,F,PW,WW,FW,w=lam(ten,0,0); s.ten=ten; s.N=N; s.d=d; s.Pg=P; s.Fg=F; n=phap(PW,FW)
        PW=lang(PW,FW,6); s.P1=PW.copy()
        if ten=='Ao': y=PW[:,1]; tay=WW[:,[i for i,t in enumerate(N) if 'arm' in t]].sum(1); k=(y<.90)&(tay<.5); PW[k,1]=.90-(.90-y[k])*1.20

        else: k=PW[:,1]<.85; PW[k,1]=.85-(.85-PW[k,1])*.955
        PW=PW+n*no(PW)[:,None]
        # lưới vẽ (giữ mép uv) chia nhỏ; lưới mô phỏng = hàn
        nP,s.F2,(uv,wt),u=chia(P,F,[d['TEXCOORD_0'].astype(float),np.eye(1)[np.zeros(len(P),int)]]); s.uv=uv; s.u=u
        Pm,Fm,(Wm,),um=chia(PW,FW,[WW]); s.P,s.F,s.W=Pm,Fm,Wm/Wm.sum(1,keepdims=True); s.nc=len(PW)
        # điểm vẽ -> điểm mô phỏng
        key={tuple(e):len(PW)+i for i,e in enumerate(um)}; s.ve=np.concatenate([w,[key[tuple(sorted((w[a],w[b])))] for a,b in u]])
        E=canh(Fm); B=doi_dien(Fm); E2=canh(FW); B2=doi_dien(FW)
        # tầng thô thứ ba: đường đi hai cạnh thô
        L=lambda e:np.linalg.norm(Pm[e[:,0]]-Pm[e[:,1]],axis=1)
        s.e=np.concatenate([B2,E2,B,E]); s.l=np.concatenate([L(B2),L(E2),L(B),L(E)]); s.c=np.concatenate([np.full(len(B2),uon[0]),np.full(len(E2),cung),np.full(len(B),uon[1]),np.full(len(E),cung)]); s.tr=np.concatenate([np.zeros(len(B2)),np.ones(len(E2)),np.zeros(len(B)+len(E))]).astype('u1')
        bd=bien(Fm); yb=Pm[bd][:,1]; s.gh=np.zeros(len(Pm)); T=cKDTree(Pm[bd[yb>(1.13 if ten=='Ao' else .8)]]); dd=T.query(Pm)[0]; s.gh=np.clip(1-dd/(.022 if ten=='Ao' else .030),0,1)*.6
        print(ten,len(Pm),len(s.e),'ghim',(s.gh>0).sum())
def ma_tran(p,q):          # q (n,4) xyzw
    x,y,z,w=q.T; R=np.stack([np.stack([1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],1),np.stack([2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],1),np.stack([2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)],1)],1); return R,p-np.einsum('nab,nb->na',R,J)
def dat(P,W,R,t): X=P+[0,DE,0]; A=np.einsum('vb,bij->vij',W,R); return np.einsum('vij,vj->vi',A,X)+W@t
def slerp(a,b,u):
    d=np.sum(a*b,1); b=b*np.where(d<0,-1,1)[:,None]; d=np.clip(abs(d),0,1); o=np.arccos(d); so=np.sin(o); f=so<1e-4; k0=np.where(f,1-u,np.sin((1-u)*o)/np.where(f,1,so)); k1=np.where(f,u,np.sin(u*o)/np.where(f,1,so)); q=a*k0[:,None]+b*k1[:,None]; return q/np.linalg.norm(q,axis=1)[:,None]
thu=[t for t in TEN]; goc_=[t for t in TEN if CHA.get(t) not in IX]
def pha(p1,q1,u):
    q=slerp(np.tile([0,0,0,1.],(len(TEN),1)),q1,u); R,_=ma_tran(J,q); p=np.zeros_like(J)
    R1,_=ma_tran(J,q1)
    for t in TEN:
        i=IX[t]; c=CHA.get(t)
        if c not in IX: p[i]=J[i]*(1-u)+p1[i]*u
        else:
            k=IX[c]; p[i]=p[k]+R[k]@(J[i]-J[k])
    return p,q
def bung(q):
    D=lambda t:ma_tran(J,q)[0][IX[t]]
    g=[];gx=0
    for b in 'lr':
        d=D('pelvis').T@D('thigh_'+b)@[0,-1,0]; g.append(np.degrees(np.arctan2(d[2],-d[1]))); gx+=np.degrees(np.arccos(np.clip((np.trace(D('thigh_'+b).T@D('calf_'+b))-1)/2,-1,1)))*.5
    ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)); ng=ss(50,86,gx)*ss(38,76,sum(g)/2); td=D('spine_03')@[0,1,0]; cu=np.clip(np.degrees(np.arctan2(td[2],td[1]))/44,0,1)*(1-ng); return (1-ng)*(1-cu)
B_W=BW[:, [ [n for n in xuong(luoi('Than')[1])[0]].index(t) if t in xuong(luoi('Than')[1])[0] else 0 for t in TEN]] if False else None
NS,_=xuong(luoi('Than')[1]); SX=[TEN.index(t) for t in NS]          # cột trọng số -> chỉ số TEN
def W_(W): r=np.zeros((len(W),len(TEN)),'f4'); r[:,SX]=W; return r
BWt=W_(BW); tayN=[i for i,t in enumerate(TEN) if any(k in t for k in('hand','index','middle','ring','pinky','thumb','lowerarm'))]
mask=(BWt[:,tayN].sum(1)<.35)
canhtay=BWt[:,[i for i,t in enumerate(TEN) if 'arm' in t or 'clavicle' in t or 'hand' in t]].sum(1); ng_t=np.clip(((1-canhtay)-.5)*2,0,1)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def bep(P,bg): h=ss(.66,.80,P[:,1])*(1-ss(.98,1.10,P[:,1])); Q=P.copy(); Q[:,2]-=bg*ng_t*h*np.maximum(0,P[:,2]-.055)*.54; return Q
def lam_do():
    q=Do('Quan',lambda P:np.full(len(P),.004)+.004*ss(.9,.6,P[:,1]),1e-9,(4e-6,1.2e-6)) ; a=Do('Ao',lambda P:np.full(len(P),.009),1e-9,(4e-6,1.2e-6))
    for d in(q,a): d.Wt=W_(d.W)
    return q,a
def chay(q,a,p1,q1,hop,ma,nk=36,yen=90,day=(.0035,.0035)):
    bg=bung(q1); G=[[],[]]; B=[]; N=[]
    for k in range(nk):
        u=k/(nk-1); u=u*u*(3-2*u); p,r=pha(p1,q1,u); R,_=ma_tran(J,r); t=p-np.einsum('nab,nb->na',R,J)
        for i,d in enumerate((q,a)): G[i].append(dat(d.P,d.Wt,R,t))
        b=dat(bep(BP,bg*u),BWt,R,t); B.append(b); N.append(phap(b,BF))
    f=open('/tmp/v_%s.bin'%ma,'wb')
    for d,dy in zip((q,a),day):
        np.array([len(d.P),len(d.e)],'i4').tofile(f); np.array([dy],'f4').tofile(f); d.e.astype('i4').tofile(f); d.l.astype('f4').tofile(f); d.c.astype('f4').tofile(f); d.tr.tofile(f); d.gh.astype('f4').tofile(f)
    np.array([len(BP)],'i4').tofile(f); mask.astype('u1').tofile(f); np.array([nk],'i4').tofile(f); [np.array(x,'f4').tofile(f) for x in (G[0],G[1],B,N)]; np.array(list(hop)+[0]*(8-len(hop)),'f4').tofile(f); np.array([yen],'i4').tofile(f); f.close()
    F='/tmp/v_quan.bin'
    if not os.path.exists(F): g=open(F,'wb'); np.array([len(q.F)],'i4').tofile(g); q.F.astype('i4').tofile(g); g.close()
    subprocess.run(['./vai','/tmp/v_%s.bin'%ma,F,'/tmp/r_%s.bin'%ma],check=True); X=np.fromfile('/tmp/r_%s.bin'%ma,'f4').reshape(-1,3); os.remove('/tmp/v_%s.bin'%ma)
    return X[:len(q.P)],X[len(q.P):],B[-1],R,t
def nap(v):
    n=len(TEN); D=np.fromfile('/tmp/dang_%s.bin'%v,'<f4').reshape(-1,8+7*n); return D[:,:8],D[:,8:].reshape(-1,n,7)[:,:,:3].astype(float),D[:,8:].reshape(-1,n,7)[:,:,3:].astype(float)
def ve(ds,tep,goc=((0,-1),(1,0)),kt=(420,560),tam=None):
    """ds: [(P,F,mau)], tô bóng bằng z-buffer C nhỏ (numpy)"""
    from PIL import Image
    O=[]
    for gx in goc:
        gx=np.array(gx,float)/np.hypot(*gx); im=np.full((kt[1],kt[0],3),150,'f4'); z=np.full(kt[::-1],-1e9)
        c=tam if tam is not None else np.array([0,.68,0]); sc=kt[1]/1.45
        for P,F,m in ds:
            r=(P[:,0]-c[0])*(-gx[1])+(P[:,2]-c[2])*gx[0]; dp=(P[:,0]-c[0])*gx[0]*0+((P[:,0]-c[0])*-gx[0]-(P[:,2]-c[2])*gx[1]); X=np.stack([kt[0]/2+r*sc,kt[1]/2-(P[:,1]-c[1])*sc],1); O_=(X,dp); N=phap(P,F); tren=np.stack([r,P[:,1],dp],1)
            Nn=np.stack([N[:,0]*(-gx[1])+N[:,2]*gx[0],N[:,1],N[:,0]*-gx[0]-N[:,2]*gx[1]],1); L=np.array([-.55,.55,.63]); sh=np.clip(Nn@L,-1,1); sh=np.where(sh>0,.28+.72*sh,.28+.1*sh)
            raster(X,dp,F,sh,np.array(m,'f4'),im,z)
        O.append(im)
    Image.fromarray(np.clip(np.concatenate(O,1),0,255).astype('u1')).save(tep)
import ctypes
if not os.path.exists('ras.so') :
    open('ras.c','w').write('''#include <math.h>
void ras(int nf,int*F,float*X,float*d,float*s,float*m,int w,int h,float*im,double*z){for(int f=0;f<nf;f++){int a=F[f*3],b=F[f*3+1],c=F[f*3+2];float x0=X[a*2],y0=X[a*2+1],x1=X[b*2],y1=X[b*2+1],x2=X[c*2],y2=X[c*2+1];float D=(x1-x0)*(y2-y0)-(x2-x0)*(y1-y0);if(fabsf(D)<1e-9)continue;int l=floorf(fminf(x0,fminf(x1,x2))),r=ceilf(fmaxf(x0,fmaxf(x1,x2))),t=floorf(fminf(y0,fminf(y1,y2))),o=ceilf(fmaxf(y0,fmaxf(y1,y2)));if(l<0)l=0;if(t<0)t=0;if(r>=w)r=w-1;if(o>=h)o=h-1;for(int y=t;y<=o;y++)for(int x=l;x<=r;x++){float u=((x-x0)*(y2-y0)-(x2-x0)*(y-y0))/D,v=((x1-x0)*(y-y0)-(x-x0)*(y1-y0))/D;if(u<-1e-4||v<-1e-4||u+v>1.0001)continue;double e=d[a]*(1-u-v)+d[b]*u+d[c]*v;if(e>z[y*w+x]){z[y*w+x]=e;float q=s[a]*(1-u-v)+s[b]*u+s[c]*v;for(int k=0;k<3;k++)im[(y*w+x)*3+k]=m[k]*q;}}}}'''); subprocess.run(['gcc','-O3','-march=native','-shared','-fPIC','-o','ras.so','ras.c','-lm'],check=True)
_r=ctypes.CDLL('./ras.so')
def raster(X,d,F,s,m,im,z):
    q=lambda a,t:np.ascontiguousarray(a,t); pt=lambda a:a.ctypes.data_as(ctypes.c_void_p); F=q(F,'i4');X=q(X,'f4');d=q(d,'f4');s=q(s,'f4'); _r.ras(len(F),pt(F),pt(X),pt(d),pt(s),pt(m),im.shape[1],im.shape[0],pt(im),pt(z))
