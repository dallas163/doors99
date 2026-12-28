"""Generate and validate the offline English edition of the same campaign."""
import json,re,sys
from pathlib import Path
from levels import generate

copy = """sum|||Picture a staircase.|Start at the larger number.|Count steps up, not the starting stair.
pairs|Star twins|Flip two cards at a time. Find every pair.|Name the row and spot of each card.|Look at new cards in order.|When a picture looks familiar, try its old spot.
race|||Imagine a line at the swings.|Follow the arrow heads.|No arrow points to the first animal. None leaves the last.
word|Build a word||Say the name of the object out loud.|Find the first sound.|Tap the letters in order, using each tile once.
maze|Guide Bip to the key||Work back from the key.|Rule out dead ends.|Trace the path backwards, then walk it forwards.
balance|Balance the scales|Pick weights for {a} kg. Tap again to remove.|Ignore weights above the target.|Try the largest weight that fits.|Subtract the chosen weights and fill the gap.
lamps|||Imagine flipping a light and its neighbours.|The outer buttons change two lights.|In two moves, lights touched twice return to their old state.
slide|Sliding tiles|Slide into the gap. Make 1 2 3 above 4 5 and a gap.|Watch the gap move.|Only a tile sharing an edge can slide.|Move the gap around a square of four tiles.
compare|Choose the sign||Picture two towers of blocks.|The sign has a mouth and a tip.|The mouth opens towards the taller tower.
program|Program Bip|Reach the flag in {n} steps. Avoid walls and repeated squares.|Trace back from the flag.|Split the route into straight runs.|Arrows always point the same way on the screen.
mirrorart|Magic mirror|Copy the picture below, flipping left and right.|Imagine a vertical mirror.|The middle column stays put.|Start each new row with the last square of the old one.
pattern|Continue the pattern||Find where the group starts again.|Compare the two groups of three.|After two groups a new one begins.
pixels|Pixel code|Numbers count filled squares in each row and column.|Find lines with only one possible fill.|Zero means empty. Three means full.|Subtract squares already marked from the number at the edge.
mirror|||Read from the end.|Cover each digit as you go.|Reverse first and only then make any extra swap.
echo|Crystal echo|Watch the flashes, then repeat their order.|Watch once. The round arrow plays it again.|Remember the flashes in pairs.|Count repeated flashes separately.
swap|Swap planets|Tap two pictures to swap. Match the pattern.|Compare groups of three.|Find the first mismatch and locate the picture you need.|Swap those two and keep the finished part still.
turn|||Point a pencil like Bip.|A turn is a quarter of a clock.|Two turns reverse you. Four bring you back.
dial|Set the clock|Set {a}. Change hours and minutes separately.|The short hand shows hours.|The long hand moves one mark per tap.|Divide minutes by five to find its mark.
minus|||Imagine ten counters.|Cover the ones you take away.|Add them back to check.
grid|Which shape is missing? No repeats in a row.||Look only at the row with the question mark.|Cross out each shape in that row.|Check which shape is left.
line|One stroke|Visit every light once. End at the flag. No diagonal moves.|Find the narrow passages.|Save a path to the flag.|Avoid cutting off any light. Tap back to undo.
arrows|Wind arrows|Top row points right except the last points down. Bottom left points up, the rest left.|Imagine a path around the edge.|Go clockwise around the corners.|Check that the arrows make a loop.
missing|||Think of the gap as a jump.|Jump first to the next ten.|Add the jumps and check by subtraction.
parity|Find the even number||Make pairs.|Only the last digit matters.|Take away twos. An odd number leaves one over.
odd|Spot the different symbol||Look along one row at a time.|Compare neighbours.|Look at the tips or the centre of each shape.
cogs|Clockwork|Point all arrows up. Each also turns the one to its right.|Which arrow is independent?|Turning the right one leaves the left one alone.|Fix the arrows from left to right.
series|Use equal steps||Picture jumps between numbers.|Compare the first two gaps.|Make one more jump of that size.
mosaic|Shape square|Change the pale tiles. Each row and column needs all three shapes.|Find a row with one movable tile.|Rule out shapes already fixed there.|Check both the row and the column after a change.
vault|Secret safe||Which digit is missing from the first pair?|Subtract the first pair from the total to find the last digit.|Subtract the second pair to get the first digit.
extra|Which one is not a fruit?||Think about what grows on trees.|Imagine making a fruit salad.|Which item would you leave out?
calendar|||Start today at zero.|Tomorrow is step one.|After Sunday go back to Monday.
repeat|Match the two groups. What is missing?||Line the groups up.|Check the starts match.|Compare the same spot in each group.
boxes|||Try each hiding place.|Count true clues for each choice.|The two blue clues are opposites, so the others must be false.
mul|||Picture equal bags.|The first number counts bags, the next counts items in each.|Add one equal amount for every bag.
division|||Share counters equally.|Hand out one each and count rounds.|Multiply rounds by people to check.
clock|What time is it?||The long hand shows minutes.|Use the hour the short hand just passed.|Each number adds five minutes from the top.
fraction|What part is blue?||Think of a chocolate bar.|Count all pieces for the bottom number.|Group matching pieces into equal blocks.
bracket|||Start inside the brackets.|That is one group.|Add two groups and then one more.
sort|Order from smallest to largest||Imagine a number line.|Compare tens, then ones.|Read downwards and swap any pair that goes down.
rebus|||Matching stars have the same value.|Set aside any plain number added to the stars.|Share the remaining total equally.
memory|Remember the code. Enter it when it disappears.||Picture each digit as an object.|Say the digits with a pause before the last.|Watch again and imagine the keys.
two|Bip has 5 packs of 6 parts. He uses 4 parts. How many are left?||All packs were full.|Multiply the pack size by the number of packs.|Take away the used parts only once."""
table={line.split('|')[0]:line.split('|')[1:] for line in copy.splitlines()}
words={'Лев':'Lion','Бык':'Bull','Лис':'Fox','Сыч':'Owl','Кит':'Whale','Жук':'Bug','Кот':'Cat','Пн':'Mon','Вт':'Tue','Ср':'Wed','Чт':'Thu','Пт':'Fri','Сб':'Sat','Вс':'Sun'}
custom={3:'Who is first? Arrows point from front to back.\nLion → Bull\nBull → Fox\nBull → Owl',38:'Who is last? Arrows point from front to back.\nWhale → Bug\nOwl → Bug\nBug → Cat',14:'Read 785 backwards.',68:'Read 5129 backwards. Then swap the first two digits.',17:'Bip faces →. Turn right twice, 90° each time. Which way now?',65:'Bip faces ↓. Turn right three times, 90° each time. Which way now?',36:'Today is Friday. What day is it in 3 days?',78:'Today is Friday. What day is it in 5 days?',46:'Only one clue is true. Where is the prize?\nNot 🔵 / In 🔵 / In 🟢 / Not 🟡',83:'Only one clue is true. Where is the prize?\nIn 🟡 / Not 🔵 / In 🔵 / Not 🟢'}
def local(q):
    i,t=q['id'],q['type']
    p,rule,*tips=table[t]
    a=words.get(q['answer'],q['answer'])
    b=q.get('board')
    steps=q.get('steps',[])
    if t=='word':
        a,rule={4:('COMET','It flies through space with a tail.'),27:('SHIP','It sails across the sea.'),64:('RAINBOW','A colourful arc after rain.'),87:('PLANET','It orbits a star.')}[i]
        q['board']=list(a[1:]+a[:1])
        q['steps']=steps=[len(a)-1]+list(range(len(a)-1))
        tips[2]=f'The first letter is {a[0]}. Say the word slowly.'
    if t=='lamps':p='Light all lamps in '+('1 move' if len(a)==1 else '2 moves')
    if t=='vault':rule=f'Three different digits from 1 to 5. First + second = {b[0]}. Second + third = {b[1]}. Total = {b[2]}.'
    if t in ['compare','pattern','grid','series','repeat','clock','fraction']:p+='\n'+q['prompt'].split('\n',1)[-1]
    q['prompt']=custom.get(i,p or q['prompt'])
    if rule:q['rule']=rule.format(a=a,n=len(steps))
    if q['options']:q['options']=[words.get(v,v) for v in q['options']]
    q['answer']=a
    q['hints']=tips
    order=' → '.join(str(v+1) for v in steps)
    explanation={1:'Start at 6. Count 7, then 8.',3:'Lion is ahead of Bull, who is ahead of both others. Lion is first.',38:'Both lines lead to Bug, then to Cat. Cat is last.',9:'Two blocks make a shorter tower. 2 < 4.',12:'Each group starts with 🔵.',14:'Read the digits from the end to get 587.',68:'Reverse to get 9215. Swap the first two to get 2915.',17:'→ then ↓ then ←.',65:'↓ then ← then ↑ then →.',19:'10 − 1 = 9. Take away 2 more to get 7.',23:'54 − 34 = 20.',39:'51 − 27 = 24.',24:'48 ends in 8, which makes four pairs.',29:'The gap is 3. Add it to 9 to get 12.',33:'A car is not a fruit.',36:'Fri → Sat → Sun → Mon.',40:'The second spot has a strawberry in the complete group.',43:'33 + 30 = 63. Add 3 more to get 66.',46:'Only yellow makes both non-blue clues false.',83:'Only green makes both non-blue clues false.',61:'The hour hand passed 7. The long hand shows 30 minutes. It is 7:30.',69:'Two of four pieces are blue. That is 1/2.',71:'6 + 8 = 14. Then 14 × 3 = 42.',75:'Share 12 equally. Each star is 6.',78:'Fri → Sat → Sun → Mon → Tue → Wed.',92:'23 − 5 = 18. Half of 18 is 9.',99:'5 × 6 = 30. Then 30 − 4 = 26.'}.get(i)
    if t in ['mul','division']:explanation=q['prompt'].replace('?',a)
    if t=='balance':explanation=' + '.join(str(b[j]) for j in steps)+' = '+a
    if t=='word':explanation='Spell it like this. '+' · '.join(a)
    if t=='grid':explanation='Cross out the shapes already in the row. The missing one is '+a
    if t=='odd':explanation=f'Look in row {int(a)//3+1}, spot {int(a)%3+1}. It contains {b[int(a)]}.'
    if t=='lamps':explanation='Count from the left. Tap '+' → '.join(a)
    if t=='maze' or t=='program':explanation='Start at the top left. Go '+' '.join(a)
    if t=='memory':explanation='Read from left to right. '+' → '.join(a)
    if t=='sort':explanation='Compare tens, then ones. '+a.replace(' ',' < ')
    if t=='vault':explanation=f'Last digit = {b[2]} − {b[0]}. First digit = {b[2]} − {b[1]}. The code is {a}.'
    if t=='dial':explanation=f'Tap +1 h {steps.count(0)} times, then +5 min {steps.count(1)} times for {a}.'
    if t=='line':order=str(q['start']+1)+' → '+order
    if t=='echo':explanation='Repeat '+order
    if t=='mosaic':explanation='Rows from the top. '+' / '.join(''.join(q['pieces'][int(v)] for v in a[j:j+3]) for j in (0,3,6))
    if t in ('mirrorart','pixels'):explanation='Rows from the top. '+' / '.join(''.join('□■'[int(v)] for v in a[j:j+3]) for j in (0,3,6))
    if not explanation:
        assert order
        explanation='Number spots from left to right, row by row. Tap '+order
    q['explain']=explanation
    assert not re.search('[А-Яа-яЁё]',json.dumps(q,ensure_ascii=False)),i
    assert not q['options'] or t=='sort' or q['options'].count(a)==1
    return q
path=Path('assets/levels/en.json')
data=[local(q) for q in generate()]
if '--check' in sys.argv:assert json.loads(path.read_text())==data
else:path.write_text(json.dumps(data,ensure_ascii=False,indent=2))
