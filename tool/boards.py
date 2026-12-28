"""Small boards with one solution, checked by exhaustive search."""
from itertools import combinations
from random import Random

def routes(path):
    out=[]
    def visit(i,seen,moves):
        if i==8:
            out.append(moves)
            return
        for step,delta in zip('↑→↓←',[-3,1,3,-1]):
            k=i+delta
            if k not in path or k in seen or abs(i%3-k%3)>1:continue
            visit(k,seen|{k},moves+step)
    visit(0,{0},'')
    return out

def flip(state,i):
    return ''.join(str(1-int(x)) if abs(i-j)<=1 else x for j,x in enumerate(state))

def switches(s):
    out=[]
    for n in range(6):
        for seq in combinations(range(5),n):
            v=s
            for i in seq:v=flip(v,i)
            if v=='11111':out.append(''.join(str(i+1) for i in seq))
    return out

def boards(rows,seed):
    r=Random(seed+29)
    tasks=[]
    for k in range(3,8):
        for inside in combinations(range(1,8),k):
            path=[0,*inside,8]
            ways=routes(path)
            if len(ways)==1:tasks.append((path,ways[0]))
    r.shuffle(tasks)
    ssets=[]
    for n in range(1,32):
        state=f'{n:05b}'
        # Five switches may have a null space. Require a unique shortest answer.
        sol=switches(state)
        if sol and sol[0] and (len(sol)==1 or len(sol[0])<len(sol[1])):ssets.append((state,sol[0]))
    ssets.sort(key=lambda t:len(t[1]))
    tasks.sort(key=lambda t:len(t[0]))
    for w in range(9):
        def patch(k,typ,prompt,board,answer,hints,explain):
            q=rows[w*11+k]
            q.update(type=typ,input=typ,board=board,prompt=prompt,options=None,answer=answer,hints=hints,explain=explain)
        path,a=tasks[w*len(tasks)//9]
        patch(5,'maze','Проведи Бипа к ключу',path,a,
              ['Нажимай соседние светлые плитки.','Ходи по сторонам, без диагоналей.','Тупик? Отмени последний шаг.'],
              'Начни в левом верхнем углу. Иди так: '+' '.join(a)+'.')
        state,a=ssets[w]
        patch(9,'lamps',f'Зажги все лампы за {len(a)} '+('ход' if len(a)==1 else 'хода'),state,a,
              ['Кнопка меняет свою лампу и соседние.','Сначала посмотри на крайние огоньки.','Если нажать дважды, всё вернётся.'],
              'Нумеруем слева направо. Нажми по порядку: '+' → '.join(a)+'. Каждое нажатие меняет и соседей.')
        if w%2==0:
            pairs=[('✦','✧'),('↗','↖'),('◆','◈'),('♧','♧'),('↓','↑'),('✚','✖'),('●','◎'),('◇','◊'),('◀','▶')]
            same,diff=pairs[w]
            spot=r.randrange(9)
            board=[same]*9
            board[spot]=diff
            patch(8,'odd','Найди другой знак',board,str(spot),
                  ['Сравни фигуры в каждом ряду.','Обрати внимание на середину и края.',f'Ищи в ряду {spot//3+1}.'],
                  f'У всех знак {same}, кроме одного {diff}. Ряд {spot//3+1}, место {spot%3+1}.')
    return rows
