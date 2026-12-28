import random,json,re,sys
from pathlib import Path
path=Path('assets/levels/levels.json')
def generate(worlds=1, seed=99163):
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
        levels.append(dict(id=i,world=w,type=kind,prompt=p,answer=a,input=mode,options=opts,
            hints=['Прочитай задание ещё раз.',h,'Попробуй нарисовать это на бумаге.'],explain=e))
    for w in range(1,worlds+1):
        if w<=2:
            for j in range(2):
                x=r.randint(2,5)+4*(w-1)+j
                y=r.randint(2,6)
                add('sum',f'{x} + {y} = ?',x+y,f'Начни с {x} и шагай вперёд.',f'Прибавь сначала 1, потом ещё {y-1}. Получится {x+y}.')
                n=3+j+w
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
    return levels
if __name__=='__main__':
    path.write_text(json.dumps(generate(),ensure_ascii=False,indent=2))
