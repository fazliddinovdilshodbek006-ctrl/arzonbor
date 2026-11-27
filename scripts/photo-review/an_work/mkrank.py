import json,os
S=json.load(open('an_sc.json'));D=set(json.load(open('reviewed.json'))) if os.path.exists('reviewed.json') else set()
sc=lambda z:max([x[1]+0.08*x[2] for x in S[z]] or [0])
L=sorted([z for z in S if S[z] and z not in D],key=lambda z:-sc(z))
json.dump(L,open('an_rank.json','w'));print(len(L),[round(sc(z),3) for z in L[:1]+L[99:100]+L[199:200]])
