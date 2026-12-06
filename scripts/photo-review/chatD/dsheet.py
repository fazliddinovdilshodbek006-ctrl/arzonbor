# dsheet.py N prefix : eng yuqori balldagi ko'rilmagan N ta -> zs3 varaqlari, dn_reviewed.json ga qo'shadi
import json,sys,os,subprocess
S=json.load(open('dn_sc.json'));rv=set(json.load(open('dn_reviewed.json'))) if os.path.exists('dn_reviewed.json') else set()
b={z:max([x[1]+0.08*x[2] for x in L],default=0) for z,L in S.items() if z not in rv}
o=sorted(b,key=lambda z:-b[z])[:int(sys.argv[1])]
json.dump(o,open('dn_rank.json','w'));json.dump(sorted(rv|set(o)),open('dn_reviewed.json','w'))
print(len(o),round(b[o[0]],3),round(b[o[-1]],3))
subprocess.run(['python3','zs3d.py','dn_sc.json','0',str(len(o)),sys.argv[2]],stderr=subprocess.DEVNULL)
