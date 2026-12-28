"""Interactive rooms. The witness is exercised by widget tests; play checks the resulting board."""
from itertools import product,combinations,permutations
from random import Random
from collections import Counter

def adj(a,b,n=3):
    return abs(a//n-b//n)+abs(a%n-b%n)==1

def walks(cells,start,end):
    def visit(path):
        if path[-1]==end:
            if len(path)==len(cells):yield path
            return
        for j in cells:
            if j not in path and adj(j,path[-1]):yield from visit(path+[j])
    return list(visit([start]))

def sums(bits):
    return [sum(bits[i*3:i*3+3]) for i in range(3)]+[sum(bits[i::3]) for i in range(3)]

def puzzles(rows,seed):
    rng=Random(seed+76)
    keep=[[1,3,4,6,10],[2,4,5,7,9],[2,3,4,9,11],[1,2,7,8,11],[1,5,8,9,10],
          [2,3,6,7,11],[2,3,4,5,8],[4,6,7,9,11],[1,3,6,10,11]]
    games='pairs word balance slide program mirrorart line dial pixels swap echo arrows cogs vault mosaic'.split()
    count=Counter()
    for w in range(9):
        old=[rows[w*11+k-1] for k in keep[w]]
        if w==0:old=old[:1]+rng.sample(old[1:],4)
        else:rng.shuffle(old)
        new=[]
        for j in range(6):
            k=games[(w*6+j)%len(games)]
            v=count[k]
            count[k]+=1
            q={}
            def setq(title,tip,board,target,steps,help1,help2,solution,**extra):
                q.update(type=k,input='quest',prompt=title,rule=tip,board=board,
                         answer=str(target),options=None,steps=list(steps),hints=[tip,help1,help2],explain=solution,**extra)
            if k=='pairs':
                cards=list('🚀🌎🐳🌞')[:3+min(v,1)]*2
                rng.shuffle(cards)
                moves=sorted(range(len(cards)),key=lambda i:cards[i])
                setq('Звёздные близнецы','Открывай по две карты. Найди все пары.',cards,'1'*len(cards),moves,'Запомни место первой картинки.','Сначала ищи знакомые картинки.','Открывай пары по номерам слева направо: '+', '.join(f'{a+1} и {b+1}' for a,b in zip(moves[::2],moves[1::2]))+'.')
            elif k=='word':
                word,tip=[('КОМЕТА','Летит в космосе с хвостом'),('КОРАБЛЬ','Плывёт по морю под парусами'),('РАДУГА','Цветная дуга после дождя'),('ПЛАНЕТА','Вращается вокруг звезды')][v]
                letters=list(word)
                rng.shuffle(letters)
                free=list(range(len(word)))
                moves=[]
                for ch in word:
                    i=next(i for i in free if letters[i]==ch)
                    moves.append(i);free.remove(i)
                setq('Собери слово',tip+'. Нажимай буквы по порядку.',letters,word,moves,'Произнеси слово вслух.','Первая буква — '+word[0]+'.','Подходит слово «'+word+'». Собери его по буквам: '+' · '.join(word))
            elif k=='balance':
                nums=[1,2,4,8,16,32][:4+min(v,2)]
                rng.shuffle(nums)
                moves=rng.sample(range(len(nums)),2+v//2)
                total=sum(nums[i] for i in moves)
                assert sum(sum(x for i,x in enumerate(nums) if flags[i])==total for flags in product(range(2),repeat=len(nums)))==1
                setq('Уравновесь весы',f'Подбери гири на {total} кг. Повторный тап убирает гирю.',nums,total,moves,'Большие гири могут быть лишними.','Посмотри, сколько не хватает.','Сложи гири: '+' + '.join(str(nums[i]) for i in moves)+f' = {total}.')
            elif k=='slide':
                cells=list('123450')
                blank=5
                undo=[]
                for _ in range(3+v*2):
                    i=rng.choice([x for x in range(6) if adj(x,blank) and (not undo or undo[-1]!=x)])
                    cells[blank],cells[i]=cells[i],cells[blank]
                    undo.append(blank);blank=i
                setq('Пятнашки','Сдвигай плитки в пустое место. Цель: 1 2 3 сверху, 4 5 и пусто снизу.',cells,'123450',undo[::-1],'Начни с верхнего ряда.','Двигать можно только соседнюю плитку.','Считай места с 1 слева направо. Нажми места: '+' → '.join(str(x+1) for x in undo[::-1]))
            elif k=='program':
                path=[[0,1,4,5,8],[0,3,6,7,8],[0,1,2,5,4,7],[0,3,6,7,4,5]][v]
                moves=[[-3,1,3,-1].index(b-a) for a,b in zip(path,path[1:])]
                code=''.join('↑→↓←'[i] for i in moves)
                setq('Запрограммируй Бипа',f'Составь путь до флага без повторов. Шагов: {len(moves)}. Тёмные клетки — стены.',path,code,moves,'Вверх и вниз — на один ряд.','Пройди путь пальцем.','Команды от старта: '+' '.join(code))
            elif k=='mirrorart':
                left=rng.sample(range(1,8),3)
                pattern=''.join(f'{i:03b}' for i in left)
                goal=''.join(f'{i:03b}'[::-1] for i in left)
                setq('Зеркальная мозаика','Отрази образец слева направо. Закрась клетки внизу.',pattern,goal,[i for i,x in enumerate(goal) if x=='1'],'Верхний ряд остаётся верхним.','Поменяй крайние столбцы местами.','Средний столбец не меняется. Ряды сверху вниз: '+' / '.join(goal[i:i+3].replace('1','■').replace('0','□') for i in (0,3,6)))
            elif k=='line':
                paths=[]
                for cells in combinations(range(9),6+min(v,2)):
                    for a,b in permutations(cells,2):
                        p=walks(cells,a,b)
                        if len(p)==1:paths.append(p[0])
                path=rng.choice(paths)
                setq('Одним росчерком','Посети все огни по одному разу. Финиш на флаге. Без диагоналей.',sorted(path),''.join(map(str,path)),path[1:],'Начни рядом с Бипом. Чтобы отменить ход, нажми предыдущую клетку.','Не оставляй отрезанных огоньков.','Считай места с 1 слева направо. Путь: '+' → '.join(str(i+1) for i in path),start=path[0],end=path[-1])
            elif k=='dial':
                h,m=[(4,30),(7,45),(9,20),(11,55)][v]
                dh,dm=[(1,2),(3,4),(4,3),(5,7)][v]
                setq('Настрой часы',f'Установи {h}:{m:02}. Одна кнопка меняет час, другая — минуты.',[h-dh,m-5*dm],f'{h}:{m}',[0]*dh+[1]*dm,'Короткая стрелка показывает часы.','Каждый шаг длинной стрелки — пять минут.',f'Нажми «+1 ч» столько раз: {dh}. Затем «+5 мин» столько раз: {dm}. Получится {h}:{m:02}.')
            elif k=='pixels':
                opts=[b for b in product(range(2),repeat=9) if sum(b)==4+v%2]
                counts=Counter(tuple(sums(b)) for b in opts)
                bits=rng.choice([b for b in opts if counts[tuple(sums(b))]==1])
                setq('Шифр художника','Цифры показывают число закрашенных клеток в каждом ряду и столбце.',sums(bits),''.join(map(str,bits)),[i for i,b in enumerate(bits) if b],'Начни с 0 или 3.','Проверяй и ряд, и столбец.','Закрась по рядам: '+' / '.join(''.join('■' if b else '□' for b in bits[i:i+3]) for i in (0,3,6)))
            elif k=='swap':
                goal=list('🌞🌙⭐🌍🚀🪐')
                rng.shuffle(goal)
                cells=goal.copy()
                moves=rng.sample(range(6),4+2*min(v,1))
                for i,jj in zip(moves[::2],moves[1::2]):cells[i],cells[jj]=cells[jj],cells[i]
                setq('Переставь планеты','Нажми две картинки, чтобы поменять их местами. Повтори образец.',cells,''.join(goal),moves,'Сравни первую пару.','Уже верные места не трогай.','По очереди меняй местами номера: '+', '.join(f'{a+1} и {b+1}' for a,b in zip(moves[::2],moves[1::2])))
            elif k=='echo':
                moves=[rng.randrange(4) for _ in range(4+v)]
                setq('Эхо кристаллов','Дождись конца вспышек. Повтори ритм по номерам.',moves,''.join(map(str,moves)),moves,'Запомни первые два номера.','Посмотри показ ещё раз.','Повтори: '+' → '.join(str(i+1) for i in moves))
            elif k=='arrows':
                target='112033'
                cells=[rng.randrange(4) for _ in target]
                moves=[i for i,x in enumerate(cells) for _ in range((int(target[i])-x)%4)]
                setq('Ветряные стрелки','Сверху направь вправо, кроме последней — вниз. Снизу первую вверх, остальные влево.',cells,target,moves,'Каждое нажатие поворачивает на четверть круга.','Получится замкнутый путь.','Верх: → → ↓. Низ: ↑ ← ←.')
            elif k=='cogs':
                moves=[i for i in range(3) for _ in range(rng.randint(1,3))]
                cells=[0]*3
                for i in moves:
                    cells[i]=(cells[i]-1)%4
                    if i<2:cells[i+1]=(cells[i+1]-1)%4
                setq('Шестерёнки','Поверни все стрелки вверх. Вместе с выбранной крутится соседняя справа.',cells,'000',moves,'Начни слева.','Правое колесо не мешает остальным.','Нажми слева направо: '+', '.join(str(moves.count(i))+' раз' for i in range(3))+'.')
            elif k=='vault':
                a,b,c=rng.sample(range(1,6),3)
                setq('Сейф следопыта',f'Три разные цифры от 1 до 5. Первая + вторая = {a+b}. Вторая + третья = {b+c}. Все вместе = {a+b+c}.',[a+b,b+c,a+b+c],f'{a}{b}{c}',[a-1,b-1,c-1],'Вычти сумму первой пары из общей.','Так найдёшь третью цифру. Затем найди первую.','Третья цифра '+str(c)+', первая '+str(a)+f'. Между ними {b}. Код {a}{b}{c}.')
            elif k=='mosaic':
                pieces=list('🔺🔵🟨')
                rng.shuffle(pieces)
                goal=''.join(str((r+c)%3) for r in range(3) for c in range(3))
                cells=list(goal)
                holes=[8,1,7,0,3,5][:3+v]
                for i in holes:cells[i]='0'
                moves=[i for i in holes for _ in range(int(goal[i]))]
                setq('Латинский квадрат','Меняй светлые плитки. В каждом ряду и столбце нужны все три фигуры.',cells,goal,moves,'Неподвижные фигуры — подсказки.','Ищи ряд с двумя известными знаками.','Ряды: '+' / '.join(''.join(pieces[int(x)] for x in goal[i:i+3]) for i in (0,3,6)),holes=holes,pieces=pieces)
            new.append(q)
        # Interleave, then shift the order so worlds do not follow the same schedule.
        group=[val for pair in zip(old,new) for val in pair]+[new[-1]]
        if w:rng.shuffle(group)
        for i,q in enumerate(group):
            q.update(world=w+1,id=w*11+i+1)
            rows[w*11+i]=q
    return rows
