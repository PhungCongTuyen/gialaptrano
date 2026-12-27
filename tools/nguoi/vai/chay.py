from mo import *
import sys,time
z=np.load('chon.npz'); H,P,Q=z['H'],z['P'],z['Q']; q,a=lam_do(); np.savez_compressed('luoi_%s.npz'%sys.argv[1],qP=q.P,aP=a.P) if sys.argv[1]=='0' else 0
for k in range(int(sys.argv[1]),len(P),2):
    if os.path.exists('kq/%d.npz'%k): continue
    h=H[k]; X,Y,b,R,t=chay(q,a,P[k],Q[k],[1 if h[1]>.5 else 0,h[5],h[2],.2685+h[3],h[4],.128],sys.argv[1],nk=30,yen=72)
    r=[]
    for d,x in ((q,X),(a,Y)): A=np.einsum('vb,bij->vij',d.Wt,R); r.append((np.linalg.solve(A,(x-d.Wt@t)[...,None])[...,0]-[0,DE,0]-d.P).astype('f4'))
    np.savez('kq/%d.npz'%k,q=r[0],a=r[1])
print('XONG')
