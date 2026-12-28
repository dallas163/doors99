import unittest,re
from levels import generate,validate
class Levels(unittest.TestCase):
    def test_seed(self):
        self.assertEqual(generate(),generate())
        self.assertNotEqual(generate(),generate(seed=32))
    def test_bad(self):
        for k,v in [('id',4),('answer','200'),('prompt','English'),('world',8),('options',['1']*4)]:
            data=generate()
            data[0][k]=v
            with self.assertRaises(AssertionError):validate(data)
    def test_math(self):
        for q in generate():
            p=q['prompt']
            t=q['type']
            n=list(map(int,re.findall(r'\d+',p)))
            if t in ['sum','minus','mul','division','bracket']:
                expr=p.split('=')[0].replace('−','-').replace('×','*').replace(':','/')
                assert re.fullmatch(r'[0-9 ()+*/-]+',expr)
                a=eval(expr,{'__builtins__':{}})
            elif t=='missing':a=n[1]-n[0]
            elif t=='count':a=p.count('🍎')
            elif t=='story':a=n[0]*n[1]
            elif t=='two':a=n[0]*n[1]-n[2]
            elif t=='series':a=n[-1]*2-n[-2]
            elif t=='rebus':a=(n[-1]-sum(n[:-1]))/2
            elif t=='parity':
                valid=[int(v) for v in q['options'] if int(v)%2==int('нечётное' in p)]
                self.assertEqual(valid,[int(q['answer'])])
                continue
            else:continue
            self.assertEqual(a,int(q['answer']))
    def test_visual(self):
        for q in generate():
            t,p,a=q['type'],q['prompt'],q['answer']
            if t=='clock':
                n=ord(p[-1])-0x1f550
                self.assertEqual(a,f'{n%12+1}:{30*(n//12):02}')
            elif t=='key':self.assertEqual(a,p[-1])
            elif t=='pattern':
                seq=p.splitlines()[1].split()[0]
                self.assertEqual(seq[:len(seq)//2],seq[len(seq)//2:])
                self.assertEqual(a,seq[0])
            elif t=='fraction':self.assertEqual(a,f"1/{4//p.count('🟦')}")
            elif t=='compare':
                x,y=map(int,re.findall(r'\d+',p))
                self.assertEqual(a,'=' if x==y else '<' if x<y else '>')
            elif t=='extra':self.assertEqual(set(q['options'])-set('🍎🍐🍌'),{a})
            elif t=='memory':self.assertIn(len(a),[3,4])
    def test_logic(self):
        for seed in [99163,32,987]:
            data=generate(seed=seed)
            for q in data:
                t,p,a,o=q['type'],q['prompt'],q['answer'],q['options']
                lines=p.splitlines()
                if t=='turn':
                    compass='↑→↓←'
                    start=next(symbol for symbol in p if symbol in compass)
                    self.assertEqual(a,compass[(compass.index(start)+p.count('вправо')-p.count('влево'))%4])
                if t=='race':
                    side=1 if 'первый' in p else 0
                    self.assertEqual(set(o)-{l.split(' → ')[side] for l in lines[1:]},{a})
                if t=='grid':
                    row=next(l for l in lines[1:] if '?' in l)
                    self.assertEqual(set(lines[0].split('Набор ')[1].split('.')[0])-set(row),{a})
                if t=='mirror':
                    v=re.search('[0-9]+',p)[0][::-1]
                    self.assertEqual(a,v[1::-1]+v[2:] if 'поменяй' in p else v)
                if t=='boxes':
                    def truth(x):
                        return sum((x in l) != ('не' in l.lower()) for l in lines[1:])
                    self.assertEqual([x for x in o if truth(x)==(3 if len(lines)==4 else 1)],[a])
                if t=='repeat':
                    left,right=lines[1].split()
                    self.assertEqual(left.replace('?',a),right)
                if t=='calendar':
                    days='Пн Вт Ср Чт Пт Сб Вс'.split()
                    self.assertEqual(a,days[(days.index(p.split()[1][:-1])+int(re.search('[0-9]',p)[0]))%7])
