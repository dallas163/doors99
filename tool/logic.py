"""Generate logic tasks with an enumerated set of candidate answers."""
from itertools import permutations
import random

def remix(rows,seed):
    rng=random.Random(seed+163)
    keep=[(1,2,3,5),(3,5,6,9),(2,3,4,11),(1,3,7,9),
          (1,5,9,10),(2,6,7,11),(2,3,4,5),(1,8,9,10),(1,3,7,11)]
    for w,slots in enumerate(keep):
        it=iter(i+w*11 for i in range(11) if i+1 not in slots)
        def put(kind,p,options,possible,h,e):
            i=next(it)
            winners=set(possible)
            assert len(winners)==1,(w,kind,winners)
            a=winners.pop()
            opts=list(options)
            assert a in opts and len(set(opts))==len(opts)==4
            rng.shuffle(opts)
            rows[i].update(type=kind,prompt=p,answer=a,options=opts,input='tap',
                hints=h,explain=e+' Ответ: '+a+'.')
        names=rng.sample('Лев Кот Кит Пёс Сыч Ёж Бык Жук Лис'.split(),4)
        a,b,c,d=names
        # A partial order has several legal completions but one extreme.
        front=w%2==0
        pairs=[(a,b),(b,c),(b,d)] if front else [(a,b),(c,b),(b,d)]
        clues=[f'{x} впереди: {y}' for x,y in pairs]
        if w>1:rng.shuffle(clues)
        k=0 if front else -1
        put('race','Кто '+('первый' if front else 'последний')+' в очереди? Стрелка от того, кто впереди.\n'+'\n'.join(x.replace(' впереди: ',' → ') for x in clues),
            names,[x[k] for x in permutations(names) if all(x.index(f)<x.index(g) for f,g in pairs)],
            ['Нарисуй очередь.','Соедини пары стрелками.','Ищи край цепочки.'],
            f'{a} перед {b}, а {b} перед {d}. '+(f'{c} тоже за {b}.' if front else f'{c} тоже перед {b}.'))
        arrows='↑→↓←'
        start=rng.randrange(4)
        turns=[rng.choice([-1,1]) for _ in range(2+w//3)]
        end=(start+sum(turns))%4
        put('turn','Бип смотрит '+arrows[start]+'. Повороты на 90°. Куда посмотрит?\n'+' · '.join('вправо' if z==1 else 'влево' for z in turns),
            arrows,[arrows[end]],['Каждый поворот — на четверть круга.','Покажи направление рукой.','Поворачивай руку по одному разу.'],
            'Путь взгляда: '+'  '.join(arrows[(start+sum(turns[:j]))%4] for j in range(len(turns)+1)))
        shapes=rng.sample(list('●▲◆■'),4)
        n=3 if w<4 else 4
        table=[shapes[i:n]+shapes[:i] for i in range(n)]
        rng.shuffle(table)
        x,y=rng.randrange(n),rng.randrange(n)
        answer=table[x][y]
        table[x][y]='?'
        if w>=4:
            for j in range(n):
                if j!=x:table[j][(y+j-x)%n]='·'
        put('grid','Без повторов в ряду. Набор '+''.join(shapes[:n])+'. Что вместо «?»\n'+'\n'.join('  '.join(row) for row in table),
            shapes,[v for v in shapes[:n] if v not in table[x] and v not in [row[y] for row in table]],
            ['Посмотри на ряд со знаком вопроса.','Сравни его с набором '+''.join(shapes[:n])+'.','Проверь столбик сверху вниз.'],
            'В нужном ряду есть '+''.join(v for v in table[x] if v!='?')+'. Из набора '+''.join(shapes[:n])+' не хватает одной фигуры.')
        code=''.join(rng.sample('123456789',3+int(w>3)))
        variants=list(map(''.join,permutations(code)))
        rev=code[::-1]
        swap=rev[1]+rev[0]+rev[2:] if w>4 else rev
        put('mirror','Прочти справа налево: '+code+('. Затем поменяй первые две цифры местами.' if w>4 else '.'),
            [swap]+rng.sample([v for v in variants if v!=swap],3),[swap],
            ['Начни с крайней правой цифры.','Запиши цифры в обратном порядке.','Проверь каждый шаг отдельно.'],
            'После чтения справа налево выходит '+rev+('. Теперь поменяй первые две цифры.' if w>4 else '.'))
        first,second,third,fourth=rng.sample(list('🍎🍋🍇🥕🍓🥝🍒🍍'),4)
        unit=[first,second,third] if w<3 else [first,second,first,third]
        loc=rng.randrange(len(unit))
        seq=unit*2
        seq[loc]='?'
        put('repeat','Две одинаковые группы. Чего не хватает?\n'+''.join(seq[:len(unit)])+'  '+''.join(unit),
            [first,second,third,fourth],[unit[loc]],['Раздели узор пополам.','Найди место пропуска.','Посмотри на это место во второй группе.'],
            f'Пропуск на месте {loc+1}. Во второй группе ищи место {loc+1}.')
        # One true statement about four boxes.
        boxes=rng.sample(list('🔵🟡🔴🟢'),4)
        x,y,z,t=boxes
        if w<3:
            lines=[f'Не {x}',f'Не {y}',f'Не {z}']
            possible=[v for v in boxes if v not in (x,y,z)]
            p='Где приз? Все подсказки верны.'
            e='Убери три зачёркнутых варианта.'
        else:
            lines=[f'Приз в {x}',f'Приз не в {y}',f'Приз не в {z}',f'Приз в {y}']
            rng.shuffle(lines)
            possible=[v for v in boxes if sum([v==x,v!=y,v!=z,v==y])==1]
            p='Верна лишь одна фраза. Где приз?'
            e=f'Для {x} верны три фразы, для {y} и {t} по две. Для {z} — одна.'
        put('boxes',p+'\n'+'\n'.join(lines),boxes,possible,
            ['Проверь каждый цвет отдельно.','Прикрой остальные варианты.','Сколько фраз теперь верны?'],e)
        days='Пн Вт Ср Чт Пт Сб Вс'.split()
        day=rng.randrange(7)
        steps=2+w//2
        target=days[(day+steps)%7]
        put('calendar',f'Сегодня {days[day]}. Какой день через {steps} дн.?',
            [target]+rng.sample([v for v in days if v!=target],3),[target],
            ['Пн Вт Ср Чт Пт Сб Вс','Завтра — первый шаг.','За воскресеньем идёт понедельник.'],
            'Шаги от сегодня: '+' → '.join(days[(day+j)%7] for j in range(steps+1)))
    return rows
