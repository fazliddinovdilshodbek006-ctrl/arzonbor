# mkb.sh name count
python3 mkrank.py >/dev/null; python3 a_zs3.py an_sc.json 0 $2 sh/$1 >/dev/null
python3 -c "
import json;R=json.load(open('reviewed.json'));it=json.load(open('sh/$1_items.json'));R+=[z for z,_ in it];json.dump(R,open('reviewed.json','w'));print(len(R))"
ls sh/$1_*.jpg
