# khớp thân đầy đủ + quần áo vào hệ của dong.glb, gộp trọng số về 79 xương
from doc import *
import json
from scipy.spatial import cKDTree
m,sk=luoi('Than'); T=m[0]; N,ib=xuong(sk); z=np.load('than.npz'); P0=z['P']; cha=json.loads(str(z['cha']))
tot=None
for p in ([0,2,1],[0,1,2]):
  for sx in (1,-1):
    for sy in (1,-1):
      for sz in (1,-1):
        Q=P0[:,p]*[sx,sy,sz]; d=cKDTree(Q).query(T['POSITION'][::50])[0].mean()
        if tot is None or d<tot[0]: tot=(d,p,(sx,sy,sz))
print(tot); Q=P0[:,tot[1]]*tot[2]
W=np.zeros((len(Q),len(N)),'f4')
for i,g in enumerate(z['G']):
    g=str(g); g=g.split('.')[0]
    while g and g not in N: g=cha.get(g,'')
    W[:,N.index(g) if g else N.index('spine_05')]+=z['W'][:,i]
W/=W.sum(1,keepdims=True); F=z['F']; n=np.cross(Q[F[:,1]]-Q[F[:,0]],Q[F[:,2]]-Q[F[:,0]]); c=Q[F].mean(1); print('huong mat ra ngoai?',np.mean(np.sum(n*(c-[0,.8,0])*[1,0,1],1)>0))
if np.sum(n*(c)*[1,0,1])<0: F=F[:,::-1]
np.savez_compressed('than_c.npz',P=Q,W=W,F=F); print(len(Q),F.shape,W.shape)
