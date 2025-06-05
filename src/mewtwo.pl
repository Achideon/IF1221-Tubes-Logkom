:- dynamic(mewtwo_warning_shown/0).
:- include('main.pl').
:- include('map.pl').
:- include('ascii.pl').
:- include('helpermain.pl').
:- include('battle.pl').


mewtwob :- 
    player_name(Name),
    clear, 
    type_string('Hey...'),
    type_string('WHATS GOING ON?????'),
    type_string('AAAAAAAAAAAAAAAAAAAAAAAAAAA'),
    ascii_falling, sleep(1.5),
    clear,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    clear,
    type_string('Ore...wa...dokoda!?'), sleep(1),
    clear,
    type_string('???? : ROAAAAAARRR'), sleep(1),
    clear,
    nl,
    type_string('Unknown Pokemon appeared!'),
    ascii_mewtwo,
    type_string('YOU...'),
    type_string('ITS YOU!!!!!!!'), 
    type_string('You...'),
    type_string('You killed my parents...'),
    type_string('my grandparents...'), 
    type_string('I promised them i will avenge you...'),
    type_string('MewTwo : HEHEHEHEHEHEEHHEHEHEH'), 
    type_string('MewTwo : then BRING IT ON!!!!!'), 
    clear, sleep(0.5),
    ascii_fight, sleep(2), clear,
    start_mewtwo_battle.


mid_fight :-
    clear,
    type_string('You are a strong one, I will admit that...'),
    clear,
    type_string('(I dont know how much longer I can hold on, but I have to fight...)'),
    type_string('(I have to...)'),
    clear,
    type_string('MewTwo : You are just like your father, you are weak'),
    type_string('MewTwo : You are so pathetic with your little friends, do you really think you can beat me?'),
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output, nl,
    type_string('ha..'),
    type_string('HAHAHAHAHAHAHAHAHAHAHAHHA'),
    clear,
    type_string('MewTwo : WHATS SO FUNNY????!!!'), nl,
    ascii_insane, nl, nl,
    type_string('MewTwo : (what is going on with him, his aura suddenly changed)'),
    type_string('MewTwo : (i feel a huge bloodlust from him, could..)'),
    type_string('MewTwo : (could it be!?)'),
    type_string('MewTwo : DID YOU JUST EVOLVED!!!'),
    clear,
    type_string('HAHAHAHAHAAAAHAHAHAHAHAHAHAHAHAHAHAH'),
    type_string('MewTwo : DONT THINK YOU COULD WIN THAT EASILY!!!'),
    type_string('In all the heavens and the earth, I alone am the honored one.'),
    type_string('MewTwo : What...what are you trying to say???'),
    type_string('a mere lowlife like you would not understand'),
    type_string('MewTwo : dont think so highly of yourself, in the end you are just a human'),
    type_string('sure i am, but still'), sleep(0.5), nl , nl,
    ascii_gojo.


end_game :- 
    clear,
    type_string('YOU HAVE DEFEATED MEWTWO!'), sleep(1), clear, 
    type_string('MewTwo : you...'),
    type_string('MewTwo : How are you so strong...'),
    type_string('MewTwo : All my life... I have never thought that this day would ever come.. '),
    type_string(''),
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output, nl, clear,
    type_string('MewTwo BackStory!'), clear,
    type_string('When i was little...'), 
    type_string('My little sister saved me from being captured by pokemon trainers. . .'), 
    type_string('Even though those memories were very vague, but I still remembered the terryfying feeling that I had...'),
    clear,
    type_string('Ever since that day, I promised that i would get stronger in order to save her...'), 
    type_string('And that I would rescue my little sister...'), 
    type_string('time has passed and my hatred grew even stronger..'), 
    type_string('but when i was ready...it was already too late...'), 
    type_string('I saw her corpse, layed around near a river...'), 
    type_string('I wanted to threw up....I wanted to cry...'), 
    type_string('but those tears just wouldnt fall down, as if something clicked...'), 
    type_string('i went berserk'), 
    type_string('Right after that, 3 trainers came up to me...'), 
    type_string('I was furious, so i blasted them'), 
    type_string('i hovered above their helpless bodies'), 
    type_string('i felt nothing'), 
    type_string('I roared so hard, the earth started trembling'),
    type_string('I hated them, i hated then'),
    type_string('I hate the fact they treat us as items, force us to battle...'),
    type_string('coincidentally, there was a nearby village'),
    type_string('so i went there and killed all of them all together'),
    type_string('I wanted them to feel what i felt'),
    type_string('And ever since that day, I made a vow to kill all the human race all together'),
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output, nl, clear,
    ascii_kill, nl,
    type_string('Youre pathetic'), nl,
    type_string('Youre weak'), nl,
    type_string('MewTwo : Hurry up and finish the job'), nl,
    type_string('MewTwo : but remember that i will comeback for you, for your kids, for your grandkids, all of them'), nl,
    type_string('Yeah sure'), nl,
    type_string('SLASH'),
    clear, nl, nl,
    ascii_end, sleep(2),
    clear.
    

start_mewtwo_battle :-
    retractall(endbattle_done),
    retractall(party(_,_,_)),
    retractall(maxHP(_,_)),
    retractall(activeIndex(_)),
    retractall(activePokemon(_,_,_,_,_)),
    retractall(enemyPokemon(_,_,_,_,_)),
    retractall(maxEnemyHP(_)),

    % contoh party pemain (bisa kamu ganti sesuai hasil game)
     % assertz(party(1, [charmeleon, 70,28,18,16], 1)),
     % assertz(party(2, [wartortle, 75,25,32,16], 2)),
     % assertz(party(3, [pikachu, 62,27,21,12], 3)),
     % assertz(party(4, [snorlax, 100,40,30,11], 4)),

    % hitung max HP masing-masing
    forall(
        party(Idx, [Name, _, _, _, Level], _),
        (
            pokemon(Name, _, _, _, HPBase, _, _, _, _, _, _),
            MaxHP is HPBase + (2 * Level) - 2,
            assertz(maxHP(Idx, MaxHP))
        )
    ),

    % set musuh: Mewtwo
    assertz(enemyPokemon(mewtwo, 250, 300, 250, 20)),
    assertz(maxEnemyHP(250)),

    % pilih Pokémon aktif
    assertz(activeIndex(1)),
    party(1, [NameX, HPX, AtkX, DefX, LevelX], _),
    assertz(activePokemon(NameX, HPX, AtkX, DefX, LevelX)),

    % status awal
    assertz(defStatus(0, 0)),
    assertz(defStatus(0, 1)),
    assertz(stunChance(0)),

    write('⚠ FINAL BATTLE: MELAWAN MEWTWO ⚠'), nl,
    printStatus.
