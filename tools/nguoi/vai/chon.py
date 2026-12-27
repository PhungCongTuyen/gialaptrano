from dacdiem import *
H,P,Q=tat_ca(); f=dd(Q); X=np.concatenate([ghep(f,v)*w for v,w in (('ao',1),('tay_l',.7),('tay_r',.7),('hong',.6),('chan_l',.5),('chan_r',.5))],1); print(X.shape)
rng=np.random.default_rng(3); chon=[int(np.argmin(np.linalg.norm(X-np.median(X,0),axis=1)))]; d=np.linalg.norm(X-X[chon[0]],axis=1)
K=230
# pha: nửa đầu trải đều xa nhau nhất, nửa sau theo mật độ (hay gặp)
while len(chon)<150: i=int(np.argmax(d)); chon.append(i); d=np.minimum(d,np.linalg.norm(X-X[i],axis=1))
print('xa nhat con lai',d.max().round(2),np.percentile(d,[50,90,99]).round(2))
while len(chon)<K: p=d**2; i=int(rng.choice(len(X),p=p/p.sum())); chon.append(i); d=np.minimum(d,np.linalg.norm(X-X[i],axis=1))
print(np.percentile(d,[50,90,99,100]).round(2)); np.savez('chon.npz',i=np.array(chon),H=H[chon],P=P[chon],Q=Q[chon]); print('ngoi',(H[chon][:,1]>.5).mean())
