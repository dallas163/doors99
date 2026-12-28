from PIL import Image,ImageDraw
import wave,math,struct,random
img=Image.new('RGB',(512,512),'#32257a')
d=ImageDraw.Draw(img)
d.rounded_rectangle((80,45,432,473),86,'#fff2bb')
d.rounded_rectangle((103,68,409,469),68,'#17b7a5')
d.rounded_rectangle((121,86,391,445),54,'#182958')
for x in [195,315]:
    d.ellipse((x-53,144,x+53,256),'#ffce54')
    d.ellipse((x-20,175,x+20,221),'#182958')
    d.line((x+38,205,x+38,242,x-9,307),'#ffce54',32)
d.ellipse((321,346,363,388),'#ffce54')
img.resize((192,192),Image.Resampling.LANCZOS).save('assets/icon.png')
r=random.Random(99)
for name,length in [('click',.07),('success',.38),('door',.49)]:
    with wave.open('assets/'+name+'.wav','wb') as f:
        f.setparams((1,2,22050,0,'NONE',''))
        for i in range(int(length*22050)):
            t=i/22050
            v={'click':r.uniform(-1,1)*math.exp(-65*t),'success':math.sin(2*math.pi*(620*t+430*t*t))*.6,'door':math.sin(2*math.pi*(145*t-65*t*t))*.5+r.uniform(-.15,.15)}[name]
            f.writeframesraw(struct.pack('<h',int(19000*v*min(1,t*900)*(1-t/length))))
