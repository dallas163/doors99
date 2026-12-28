from coach import coach
from quests import puzzles
from boards import boards, routes, switches
from logic import remix
import random,json,re,sys
from pathlib import Path
path=Path('assets/levels/levels.json')
def generate(worlds=9, seed=99163):
    r=random.Random(seed)
    levels=[]
    def add(kind,p,a,h,e,opts=None,mode=None):
        i=len(levels)+1
        a=str(a)
        if mode is None:
            mode='choice' if opts or i%2 else 'keypad'
        if mode=='choice' and not opts:
            n=int(a)
            opts=[n]+r.sample([j for j in range(max(0,n-4),min(20 if w<3 else 100,n+4)+1) if j!=n],3)
        if opts:
            opts=list(map(str,opts))
            r.shuffle(opts)
            if mode=='drag' and ' '.join(opts)==a:opts.reverse()
        tips={
          'count':('Разбей яблоки на две группы.','Проверь, считая справа налево.'),
          'compare':('Представь две башни из кубиков.','Если башни равны, нужны две черты.'),
          'clock':('Найди короткую стрелку.','Внизу длинная стрелка означает половину часа.'),
          'fraction':('Сколько всего клеток?','Сколько раз синяя часть помещается в целом?'),
          'memory':('Посмотри на код снова.','Запоминай по две цифры.'),
          'key':('Посмотри на замок.','Поверни рисунок мысленно и проверь контур.'),
          'sort':('Ищи самое маленькое число.','При равных десятках сравни единицы.'),
          'pattern':('Посмотри на первые фигуры.','Что идёт после последней фигуры в первой группе?')
        }
        first,last=tips.get(kind,('Прочитай задание ещё раз.','Попробуй нарисовать это на бумаге.'))
        levels.append(dict(id=i,world=w,type=kind,prompt=p,answer=a,input=mode,options=opts,
            hints=[first,h,last],explain=e))
    for w in range(1,worlds+1):
        if w<=2:
            for j in range(2):
                x=r.randint(2,5)+4*(w-1)+j
                y=r.randint(2,6)
                add('sum',f'{x} + {y} = ?',x+y,f'Начни с {x} и шагай вперёд.',f'Прибавь сначала 1, потом ещё {y-1}. Получится {x+y}.')
                n=4+j+2*(w-1)
                add('count','Сколько яблок?\n'+'🍎'*n,n,'Считай слева направо.',f'Вот три яблока и ещё {n-3}. Всего {n}.')
                v=x if j and w==2 else x+(-1 if j else 2)
                sign='=' if x==v else '>' if x>v else '<'
                add('compare',f'Выбери знак\n{x} □ {v}',sign,'Широкий край смотрит на большее число.',f'Сравни кучки по {x} и {v} кубиков. Получится {x} {sign} {v}.',['<','=','>'],'tap')
                add('minus',f'{x+y} − {y} = ?',x,'Шагай назад по одному.',f'Убери 1, останется {x+y-1}. Убери ещё {y-1}, останется {x}.')
                shapes=list('🔵🔺🟩⭐')
                r.shuffle(shapes)
                unit=shapes[:w+1]
                add('pattern','Повтори узор\n'+''.join(unit*2)+' ?',unit[0],'Найди повторяющуюся часть.','Группа '+''.join(unit)+' закончилась. Начни снова с '+unit[0]+'.',shapes,'tap')
            add('minus',f'20 − {w+6} = ?',14-w,'Отними сначала от десятка.',f'10 − {w+6} = {4-w}. Добавь 10, получится {14-w}.',mode='keypad')
        elif w<=4:
            for j in range(2):
                a=r.randint(12,28)+10*(w-3)
                b=r.randint(12,35)
                add('sum',f'{a} + {b} = ?',a+b,'Прибавь сначала десятки.',f'{a} + {b//10*10} = {a+b//10*10}. Ещё {b%10} даст {a+b}.')
                add('missing',f'{b} + □ = {a+b}',a,'Вычти известное число из суммы.',f'Ищем часть суммы. {a+b} − {b} = {a}.')
                d=w+j+w-3
                add('series',f'Шаг одинаковый\n{d}, {2*d}, {3*d}, ?',4*d,'Найди разницу соседей.',f'Шаг равен {d}. Значит, {3*d} + {d} = {4*d}.')
                n=r.randrange(10,80,2)
                odd=j==1
                add('parity','Найди '+('нечётное' if odd else 'чётное'),n+j,'Разбей предметы на пары.',f'Проверь последнюю цифру. Только у числа {n+j} '+('один без пары.' if odd else 'все в парах.'),[n+j,n+3-j,n+5-j,n+7-j],'tap')
                add('minus',f'{a+b} − {a} = ?',b,'Сначала убери десятки.',f'{a+b} − {a//10*10} = {b+a%10}. Затем вычти {a%10}. Осталось {b}.')
            add('extra','Что лишнее среди фруктов?','🚗' if w==3 else '⚽','Что нельзя съесть?','Яблоко, груша и банан — фрукты. Убери другой предмет.',['🍎','🍐','🍌','🚗' if w==3 else '⚽'],'tap')
        elif w<=6:
            for j in range(3):
                a=2+j+w-5
                b=r.randint(3,5) if w==5 else r.randint(6,9)
                add('mul',f'{a} × {b} = ?',a*b,'Замени умножение сложением.', ' + '.join([str(b)]*a)+f' = {a*b}.')
                add('division',f'{a*b} : {a} = ?',b,'Вспомни таблицу умножения.',f'Подбери множитель. {a} × {b} = {a*b}, значит ответ {b}.')
                boxes='коробки' if b<5 else 'коробок'
                balls='мяча' if a<5 else 'мячей'
                add('story',f'У Бипа {b} {boxes}. В каждой по {a} {balls}. Сколько мячей?',a*b,'Сложи равные группы.',f'Групп — {b}, в каждой по {a}. Умножаем {b} × {a} = {a*b}.',mode='keypad')
            for j in range(2):
                hour=w+j
                opts=[f'{h}:{m}' for h in (hour,hour+1) for m in ['00','30']]
                add('clock','Который час?\n'+chr(0x1f550+hour-1+12*j),opts[j],'Длинная стрелка показывает минуты.',f'Короткая уже дошла до {hour}. Длинная показывает {30*j} минут. Сейчас {opts[j]}.',opts)
        elif w<=8:
            for j in range(2):
                a=6+2*(w-7)+j
                b=r.randint(4,9)
                add('mul',f'{a} × {b} = ?',a*b,'Умножь на число на один меньше.',f'{a-1} × {b} = {(a-1)*b}. Добавь {b}, получится {a*b}.')
                add('bracket',f'({a} + {b}) × 3 = ?',(a+b)*3,'Начни со скобок.',f'{a} + {b} = {a+b}. Теперь {a+b} × 3 = {(a+b)*3}.')
                n=4 if j else 2
                add('fraction','Какая часть синяя?\n'+('🟦'*(4//n)+'⬜'*(4-4//n))[::1 if w==7 else -1],f'1/{n}','Сравни синие клетки со всеми клетками.',f'Синих клеток из четырёх — {4//n}. Это 1/{n}.',['1/2','1/4','3/4','4/4'])
                nums=sorted(r.sample(range(11,99),4))
                add('sort','Расставь от меньшего к большему',' '.join(map(str,nums)),'Сначала сравни десятки.','Начни с наименьшего. Дальше так: '+' < '.join(map(str,nums))+'.',nums,'drag')
                add('rebus',f'⭐ + ⭐ = {2*a}\n⭐ = ?',a,'Раздели сумму поровну.',f'Звёзды равны. {2*a} : 2 = {a}.',mode='keypad')
            add('division',f'{w*7} : {w} = ?',7,'Подбери множитель.',f'{w} × 7 = {w*7}. Частное равно 7.')
        else:
            for j in range(3):
                code=''.join(r.sample('123456789',3+min(1,j)))
                add('memory','Запомни код и введи его после исчезновения',code,'Проговори цифры по порядку.','Читай слева направо по одной цифре: '+' → '.join(code)+'.',mode='keypad')
                shapes=list('▲●◆■')
                add('key','Найди ключ такой же формы\n🔒 '+shapes[j],shapes[j],'Сравни уголки и стороны.','Посмотри на контур замка. Ему подходит '+shapes[j]+'.',shapes,'tap')
                a=5+j
                add('two',f'Было {a} наборов по 6 деталей. Бип взял 4 детали. Сколько осталось?',a*6-4,'Сначала найди, сколько было.',f'{a} × 6 = {a*6}. Вычти 4, останется {a*6-4}.')
            add('bracket','(18 − 9) × 8 = ?',72,'Начни с разности.','18 − 9 = 9. Затем 9 × 8 = 72.')
            add('rebus','⭐ + ⭐ + 5 = 23\n⭐ = ?',9,'Вычти пять, потом раздели поровну.','23 − 5 = 18. Затем 18 : 2 = 9.',mode='keypad')
    return coach(puzzles(boards(remix(levels,seed),seed),seed))
def validate(rows):
    expected=generate()
    assert len(rows)==len(expected)==99
    for i,(q,ref) in enumerate(zip(rows,expected),1):
        assert q['id']==i and q['world']==(i-1)//11+1,i
        assert q==ref, f'Комната {i}: задание не соответствует генератору мира'
        assert len(set(q["hints"]))==len(q["hints"])==3 and all(h not in q["prompt"]+" "+q.get("rule","") and q["prompt"] not in h and h!=q["answer"] for h in q["hints"]),i
        for s in [q['prompt'],q['explain'],*q['hints'],q['answer'],*(q['options'] or [])]:
            assert s.strip() and not re.search('[a-zA-Z]',s),i
        o=q['options']
        a=q['answer']
        if q["input"]=="quest":
            assert q["steps"] and q["rule"] and len(q["hints"])==3; continue
        if q["type"]=="maze":
            assert routes(q["board"])==[a]; continue
        if q["type"]=="lamps":
            sols=switches(q["board"]); assert [v for v in sols if len(v)<=len(a)]==[a]; continue
        if q["type"]=="odd":
            assert [str(i) for i,v in enumerate(q["board"]) if q["board"].count(v)==1]==[a]; continue
        if o:
            assert len(set(o))==len(o)
            if q['input']=='drag':
                assert sorted(map(int,o))==list(map(int,a.split()))
            else: assert o.count(a)==1
        else: assert a.isdigit() and len(a)<=4 and q['input']=='keypad'
        if q['world']<=2 and a.isdigit() and q["type"]!="mirror": assert 0<=int(a)<=20
        if q['world']<=4 and a.isdigit() and q["type"]!="mirror": assert int(a)<=100
    print('Проверено 99 комнат')
if __name__=='__main__':
    if '--check' in sys.argv:validate(json.loads(path.read_text()))
    else:path.write_text(json.dumps(generate(),ensure_ascii=False,indent=2))
