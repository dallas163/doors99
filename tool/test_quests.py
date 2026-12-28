from itertools import permutations,product
from collections import Counter
import unittest
from quests import adj,walks,sums
from levels import generate

class QuestTests(unittest.TestCase):
    def test_mix(self):
        rows=generate()
        self.assertEqual(len(set(q['type'] for q in rows)),42)
        for w in range(9):
            world=rows[w*11:w*11+11]
            self.assertEqual(len(set(q['type'] for q in world)),11)
            self.assertEqual(sum(q['input']=='quest' for q in world),6)
        self.assertLessEqual(max(Counter(q['type'] for q in rows).values()),4)

    def test_solutions(self):
        for q in generate():
            if q['input']!='quest':continue
            k,b,a,m=q['type'],q['board'],q['answer'],q['steps']
            if k=='mosaic':
                solutions=[''.join(p) for p in product('012',repeat=9)
                    if all(i in q['holes'] or p[i]==b[i] for i in range(9))
                    and all(len(set(p[r::3]))==len(set(p[3*r:3*r+3]))==3 for r in range(3))]
            elif k=='program':
                solutions=[]
                def visit(path,code):
                    if len(code)==len(m):
                        if path[-1]==b[-1]:solutions.append(code)
                        return
                    for arrow,delta in zip('↑→↓←',[-3,1,3,-1]):
                        i=path[-1]+delta
                        if i in b and i not in path and adj(path[-1],i):visit(path+[i],code+arrow)
                visit([0],'')
            elif k=='line':solutions=[''.join(map(str,p)) for p in walks(b,q['start'],q['end'])]
            elif k=='vault':
                solutions=[f'{x}{y}{z}' for x,y,z in permutations(range(1,6),3) if [x+y,y+z,x+y+z]==b]
            elif k=='balance':
                solutions=[a for f in product([0,1],repeat=len(b)) if sum(x*y for x,y in zip(f,b))==int(a)]
            elif k=='pixels':
                solutions=[''.join(map(str,v)) for v in product([0,1],repeat=9) if sums(v)==b]
            elif k=='slide':
                cells=b.copy()
                for cell in m:
                    i=cells.index('0')
                    self.assertTrue(adj(i,cell))
                    cells[cell],cells[i]=cells[i],cells[cell]
                solutions=[''.join(cells)]
            elif k=='word':solutions=[''.join(b[i] for i in m)]
            elif k=='pairs':
                self.assertEqual(len(set(m)),len(b))
                self.assertTrue(all(b[i]==b[j] for i,j in zip(m[::2],m[1::2])))
                solutions=['1'*len(b)]
            elif k=='echo':solutions=[''.join(map(str,b))]
            elif k=='swap':
                cells=b.copy()
                for i,j in zip(m[::2],m[1::2]):cells[i],cells[j]=cells[j],cells[i]
                solutions=[''.join(cells)]
            elif k=='mirrorart':solutions=[''.join(b[j:j+3][::-1] for j in (0,3,6))]
            elif k=='dial':solutions=[f'{b[0]+m.count(0)}:{b[1]+m.count(1)*5}']
            elif k in ('cogs','arrows'):
                cells=b.copy()
                for i in m:
                    cells[i]=(cells[i]+1)%4
                    if k=='cogs' and i<2:cells[i+1]=(cells[i+1]+1)%4
                solutions=[''.join(map(str,cells))]
            else:self.fail(k)
            self.assertEqual(solutions,[a],q['id'])
