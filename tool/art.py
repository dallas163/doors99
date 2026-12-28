"""Small stereo interface sounds with early reflections."""
import math,struct,wave,random
r=random.Random(99)
rate=24000
for name,tones in {'click':[720,1020],'door':[180,360,540,720],'hint':[510,760,1020],
                   'retry':[455,365],'success':[587,740,880,1174]}.items():
    gap=.025 if name=='click' else .102
    decay=.034 if name=='click' else .145
    n=int(rate*(len(tones)*gap+decay*4))
    stereo=[[0.0]*n for _ in range(2)]
    for k,f in enumerate(tones):
        for i in range(int(rate*decay*4)):
            t=i/rate
            v=math.exp(-t/decay)*min(1,t*260)
            phase=2*math.pi*f*(t+.0007*math.sin(21*t))
            y=v*(math.sin(phase)+.27*math.sin(2.01*phase)+.12*math.sin(3*phase))
            if name=='door':y+=r.uniform(-1,1)*v*.34
            for ch in [0,1]:
                j=i+int(rate*gap*k)
                stereo[ch][j]+=y*(1 if ch==k%2 else .65)
                echo=j+int((.075+ch*.037)*rate)
                if echo<n:stereo[1-ch][echo]+=y*.19
    with wave.open('assets/'+name+'.wav','wb') as out:
        out.setparams((2,2,rate,0,'NONE',''))
        out.writeframes(b''.join(struct.pack('<h',int(math.tanh(v*.5)*23000)) for pair in zip(*stereo) for v in pair))
