# từ các dáng đã mô phỏng -> thành phần nếp (blend shape) từng vùng + hàm dáng->trọng số
from dacdiem import *
import glob
z=np.load('chon.npz'); ID=[k for k in range(len(z['P'])) if os.path.exists('kq/%d.npz'%k)]; P1,Q1=z['P'][ID],z['Q'][ID]; print('dang',len(ID))
q,a=lam_do(); f=dd(Q1); print({k:v.shape for k,v in f.items()} if 0 else '')
def bon(W):
    W=W.copy(); W[W<np.sort(W,1)[:,-4:-3]]=0; return W/W.sum(1,keepdims=True)
RT=[]
for k in range(len(ID)): p,r=pha(P1[k],Q1[k],1.); R,_=ma_tran(J,r); RT.append((R,p-np.einsum('nab,nb->na',R,J)))
D={}
for t,d in (('q',q),('a',a)):
    d.W4=bon(d.Wt); X=np.zeros((len(ID),len(d.P),3),'f4')
    for i,k in enumerate(ID):
        R,tt=RT[i]; r=np.load('kq/%d.npz'%k)[t]; x=dat(d.P+r,d.Wt,R,tt); A=np.einsum('vb,bij->vij',d.W4,R); y=x-d.W4@tt-np.einsum('vij,vj->vi',A,d.P+[0,DE,0]); At=np.swapaxes(A,1,2); X[i]=np.linalg.solve(At@A+.015*np.eye(3),np.einsum('vij,vj->vi',At,y)[...,None])[...,0]*1.015
    D[t]=X; e=np.linalg.norm(X,axis=2); print(t,'lech tb %.4f p99 %.4f max %.3f'%(e.mean(),np.percentile(e,99),e.max()))
    # điểm hỏng: chặn độ lệch quá đáng so với hàng xóm
def cot(ks): return [i for i,t in enumerate(TEN) if any(k in t for k in ks)]
def mem(d,w,k=25):
    E=canh(d.F); b=np.bincount(E.ravel(),minlength=len(w))
    for _ in range(k): s=np.zeros_like(w); np.add.at(s,E[:,0],w[E[:,1]]); np.add.at(s,E[:,1],w[E[:,0]]); w=.5*w+.5*s/b
    return w
wl=mem(a,a.Wt[:,cot(['arm_l','arm_twist_01_l','arm_twist_02_l'])].sum(1)); wr=mem(a,a.Wt[:,cot(['arm_r','arm_twist_01_r','arm_twist_02_r'])].sum(1))
cl=mem(q,q.Wt[:,cot(['thigh_l','thigh_twist_01_l','thigh_twist_02_l','calf_l','calf_twist_01_l','calf_twist_02_l','foot_l'])].sum(1)); cr=mem(q,q.Wt[:,cot(['thigh_r','thigh_twist_01_r','thigh_twist_02_r','calf_r','calf_twist_01_r','calf_twist_02_r','foot_r'])].sum(1))
V={'ao':('a',1-np.clip(wl+wr,0,1)),'tay_l':('a',wl),'tay_r':('a',wr),'hong':('q',1-np.clip(cl+cr,0,1)),'chan_l':('q',cl),'chan_r':('q',cr)}
SO={'ao':26,'tay_l':9,'tay_r':9,'hong':12,'chan_l':14,'chan_r':14}; M=64
TB={t:np.median(D[t],0) for t in D}
def tam(X,m):          # k-means
    rng=np.random.default_rng(1); c=X[rng.choice(len(X),m,replace=False)]
    for _ in range(30): i=np.argmin(((X[:,None]-c[None])**2).sum(2),1); c=np.stack([X[i==k].mean(0) if (i==k).any() else c[k] for k in range(m)])
    return c
def loi(X,c,s): return np.concatenate([np.exp(-((X[:,None]-c[None])**2).sum(2)/(2*s*s)),X,np.ones((len(X),1))],1)
def day(X,Y,c,s,lam): Fi=loi(X,c,s); G=Fi.T@Fi+lam*np.eye(Fi.shape[1]); return np.linalg.solve(G,Fi.T@Y)
RA={}
def can(F_,Fk,s): d=((F_[:,None]-Fk[None])**2).sum(2); w=np.exp(-(d-d.min(1,keepdims=True))/(2*s*s)); return w/w.sum(1,keepdims=True)
def tuyen(F_,C,lam=3.): X=np.concatenate([F_,np.ones((len(F_),1))],1); G=X.T@X+lam*np.eye(X.shape[1]); G[-1,-1]-=lam; return np.linalg.solve(G,X.T@C)
co1=lambda F_:np.concatenate([F_,np.ones((len(F_),1))],1)
if __name__=='__main__':
  for v,(t,w) in V.items():
    X=(D[t]-TB[t])*w[:,None]; ix=np.where(w>.002)[0]; Y=X[:,ix].reshape(len(ID),-1); m0=Y.mean(0); U,S,Vt=np.linalg.svd(Y-m0,full_matrices=False); n=SO[v]; ex=(S[:n]**2).sum()/(S**2).sum(); C=U[:,:n]*S[:n]; F_=ghep(f,v)
    dn=np.sqrt(((F_[:,None]-F_[None])**2).sum(2)); np.fill_diagonal(dn,9); L_=tuyen(F_,C); Rs=C-co1(F_)@L_; kq=[]
    for s in (.06,.09,.12,.16,.2,.28,.4):
        d=dn**2; w_=np.exp(-(d-d.min(1,keepdims=True))/(2*s*s)); np.fill_diagonal(w_,0); w_/=w_.sum(1,keepdims=True); pr=co1(F_)@L_+w_@Rs; kq.append((((pr-C)**2).sum()/(C**2).sum(),s,(pr**2).sum()/(C**2).sum()))
    b=min(kq); s=[k for k in kq if k[0]<b[0]*1.12][0][1]          # trong các mức gần tốt nhất, lấy mức sắc nhất
    print(v,len(ix),'giu %.3f'%ex,'gan nhat %.2f'%np.median(dn.min(1)),' '.join('%.2f:%.3f(%.2f)'%(k[1],k[0],k[2]) for k in kq),'->',s)
    s=max(s,.09); RA[v]=dict(t=t,ix=ix,m0=m0.reshape(-1,3),U=Vt[:n].reshape(n,-1,3),c=F_,s=s,B=np.concatenate([Rs,L_]),C=C,F=F_)
  import pickle; pickle.dump(dict(RA=RA,TB=TB,ID=ID),open('hoc.pkl','wb'))
