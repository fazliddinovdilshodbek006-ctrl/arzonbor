# clipsc.py ids.json res.json out.json : har nomzodga CLIP ball (nom o'xshashligi + "mahsulot rasmi")
import json,sys,os,torch,open_clip,re,time
from PIL import Image
torch.set_num_threads(2)
m,_,pre=open_clip.create_model_and_transforms('ViT-B-32',pretrained='laion2b_s34b_b79k');m.eval()
tok=open_clip.get_tokenizer('ViT-B-32')
ids=json.load(open(sys.argv[1]));Q=json.load(open('an_q.json'));R=json.load(open(sys.argv[2]));out=sys.argv[3]
S=json.load(open(out)) if os.path.exists(out) else {}
P=tok(['a product package photo on a white background','a photo of a person','a photo of food on a plate','an advertising banner with text','a photo of a store shelf','a screenshot of a website'])
with torch.no_grad(): PT=m.encode_text(P);PT/=PT.norm(dim=-1,keepdim=True)
t0=time.time()
for k,z in enumerate(ids):
  if z in S: continue
  L=(R.get(z) or [])[:10];ims=[];fs=[]
  for c in L:
    try: im=Image.open(c[1]).convert('RGB');ims.append(pre(im));fs.append(c[1])
    except: pass
  if not ims: S[z]=[];continue
  nm=re.sub(r'\s+',' ',Q[z][0])[:200]
  with torch.no_grad():
    I=m.encode_image(torch.stack(ims));I/=I.norm(dim=-1,keepdim=True)
    T=m.encode_text(tok([nm]));T/=T.norm(dim=-1,keepdim=True)
    sn=(I@T.T).squeeze(1);pp=(100*I@PT.T).softmax(-1)[:,0]
  S[z]=[[f,round(float(a),3),round(float(b),3)] for f,a,b in zip(fs,sn,pp)]
  if k%100==0:
    json.dump(S,open(out+'.tmp','w'));os.replace(out+'.tmp',out);print(k,len(ids),round(time.time()-t0),flush=True)
json.dump(S,open(out,'w'));print('done')
