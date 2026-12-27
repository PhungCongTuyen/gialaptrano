# lưới vải: hàn điểm, chia nhỏ một lần, làm rộng, cạnh + uốn + chỗ khâu
from doc import *
import sys
from scipy.spatial import cKDTree
JT=json.load(open('/tmp/dang_ten.json')); TEN=JT['ten']; J=np.array(JT['J']); DE=0.0188
th=np.load('than_c.npz'); BP,BW,BF=th['P'],th['W'],th['F']
def chia(P,F,at):
    e=np.sort(np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]),1); u,inv=np.unique(e,axis=0,return_inverse=True); inv=inv.ravel(); n=len(P); m=inv.reshape(3,-1).T+n
    P2=np.concatenate([P,P[u].mean(1)]); a2=[np.concatenate([a,a[u].mean(1)]) for a in at]
    return P2,np.concatenate([np.stack([F[:,0],m[:,0],m[:,2]],1),np.stack([F[:,1],m[:,1],m[:,0]],1),np.stack([F[:,2],m[:,2],m[:,1]],1),m]),a2,u
def phap(P,F):
    n=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]); N=np.zeros_like(P); [np.add.at(N,F[:,i],n) for i in range(3)]; return N/np.maximum(np.linalg.norm(N,axis=1),1e-12)[:,None]
def canh(F): return np.unique(np.sort(np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]),1),axis=0)
def lang(P,F,k,giu=None,lam=.5):
    E=canh(F); b=np.bincount(E.ravel(),minlength=len(P))[:,None]; P=P.copy()
    bd=bien(F)
    for _ in range(k):
        s=np.zeros_like(P); np.add.at(s,E[:,0],P[E[:,1]]); np.add.at(s,E[:,1],P[E[:,0]]); q=P+lam*(s/np.maximum(b,1)-P); q[bd]=P[bd]; P=q
    return P
def bien(F):
    e=np.sort(np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]),1); u,c=np.unique(e,axis=0,return_counts=True); return np.unique(u[c==1])
def lam(ten,rong,dai):
    m,sk=luoi(ten); N,_=xuong(sk); d=m[0]; W=np.zeros((len(d['POSITION']),len(N)),'f4')
    for k in range(4): np.add.at(W,(np.arange(len(W)),d['JOINTS_0'][:,k].astype(int)),d['WEIGHTS_0'][:,k])
    W/=W.sum(1,keepdims=True); P,F=d['POSITION'].astype(float),d['F']; U,w=np.unique(np.round(P,5),axis=0,return_inverse=True); w=w.ravel(); PW=np.zeros((len(U),3)); PW[w]=P; WW=np.zeros((len(U),W.shape[1])); WW[w]=W; FW=w[F]
    ok=(FW[:,0]!=FW[:,1])&(FW[:,1]!=FW[:,2])&(FW[:,0]!=FW[:,2]); print(ten,'suy bien',(~ok).sum(),'bien',len(bien(FW[ok])))
    # phần tử rời?
    p=np.arange(len(PW))
    for _ in range(200):
        q=p.copy(); [np.minimum.at(q,FW[:,a],p[FW[:,b]]) for a in range(3) for b in range(3)]
        if (q==p).all(): break
        p=q
    print('manh',np.unique(p,return_counts=True)[1][:12]); return N,d,P,F,PW,WW,FW[ok],w
if __name__=='__main__':
    for t in ('Ao','Quan'):
        N,d,P,F,PW,WW,FW,w=lam(t,0,0); n=phap(PW,FW); T=cKDTree(BP); dd,i=T.query(PW); bn=phap(BP,BF); s=np.sum((PW-BP[i])*bn[i],1); print('khe ho voi nguoi (cm) pct',np.percentile(s*100,[1,10,25,50,75,90,99]).round(2)); print('phap ra ngoai',np.mean(np.sum(n*bn[i],1)>0))
        bd=bien(FW); print('bien y',np.histogram(PW[bd][:,1],8))
