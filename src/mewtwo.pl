:- dynamic(bossbattle/1).
:- dynamic(midtriggered/1).
:- dynamic(endbattle_done/1).
:- include('map.pl').
:- include('ascii.pl').
:- include('helpermain.pl').
:- include('battle.pl').


mewtwob :- 
    retract(bossbattle(0)),
    assertz(bossbattle(1)),
    player_name(Name),
    clear, 
    write(Name), write(' : '), type_string('Hey...'),
    write(Name), write(' : '), type_string('WHATS GOING ON?????'),
    write(Name), write(' : '), type_string('AAAAAAAAAAAAAAAAAAAAAAAAAAA'),
    ascii_falling, sleep(1.5),
    clear,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    clear,
    write(Name), write(' : '),type_string('Ore...wa...dokoda!?'), sleep(1),
    clear,
    write('??????? : '), type_string(' ROAAAAAARRR'), sleep(1),
    clear,
    nl,
    type_string('Unknown Pokemon appeared!'),
    ascii_pokemon(mewtwo),
    write(Name), write(' : '), type_string('YOU...'),
    write(Name), write(' : '), type_string('ITS YOU!!!!!!!'), 
    write(Name), write(' : '), type_string('You...'),
    write(Name), write(' : '), type_string('You killed my parents...'),
    write(Name), write(' : '), type_string('my grandparents...'), 
    write(Name), write(' : '), type_string('I promised them i will avenge you...'),
    type_string('MewTwo : HEHEHEHEHEHEEHHEHEHEH'), 
    type_string('MewTwo : then BRING IT ON!!!!!'), 
    clear, sleep(0.5),
    ascii_fight, sleep(2), clear,
    start_mewtwo_battle.


mid_fight :-
    retract(midtriggered(0)),
    assertz(midtriggered(1)),
    player_name(Name),
    clear,
    write(Name), write(' : '), type_string('You are a strong one, I will admit that...'),
    clear,
    write(Name), write(' : '),type_string('(I dont know how much longer I can hold on, but I have to fight...)'),
    write(Name), write(' : '),type_string('(I have to...)'),
    clear,
    type_string('MewTwo : You are just like your father, you are weak'),
    type_string('MewTwo : You are so pathetic with your little friends, do you really think you can beat me?'),
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output, nl,
    write(Name), write(' : '), type_string('ha..'),
    write(Name), write(' : '), type_string('HAHAHAHAHAHAHAHAHAHAHAHHA'),
    clear,
    write('MewTwo : '), type_string('WHATS SO FUNNY????!!!'), nl,
    ascii_insane, nl, nl,
    write('MewTwo : '), type_string(' (what is going on with him, his aura suddenly changed)'),
    write('MewTwo : '), type_string(' (i feel a huge bloodlust from him, could..)'),
    write('MewTwo : '), type_string(' (could it be!?)'),
    write('MewTwo : '), type_string(' DID YOU JUST EVOLVED!!!'),
    clear,
    write(Name), write(' : '), type_string('HAHAHAHAHAAAAHAHAHAHAHAHAHAHAHAHAHAH'),
    write('MewTwo : '), type_string(' DONT THINK YOU COULD WIN THAT EASILY!!!'),
    ascii_portal, nl, nl,
    write(Name), write(' : '), type_string('WHAT ARE YOU DOING????'),
    write('MewTwo : '), type_string('HAHAHAAHAHAH, COME HERE YOU LITTLE SHIT!'), nl,
    ascii_dragging, clear,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(2), clear,
    ascii_oldhouse, sleep(2), clear,
    write(Name), write(' : '), type_string('WHERE ARE WE???'),
    write(Name), write(' : '), type_string('wait. . .'),
    write(Name), write(' : '), type_string('(is this my house?)'),
    write('MewTwo : '), type_string('remember this place?'),
    write('MewTwo : '), type_string('Cause I know I can'),
    write('MewTwo : '), type_string('HAHAHAHAHAAHAHAHAHAHAHAHAHA'), sleep(2),
    write(Name), write(' : '), type_string('You made a big mistake'),
    write(Name), write(' : '), type_string('You '),
    write(Name), write(' : '), type_string('Are '),
    write(Name), write(' : '), type_string('a Dead Man Walking'),
    ascii_insane2, sleep(2), clear,
    write(Name), write(' : '), type_string('In all the heavens and the earth, I alone am the honored one.'),
    type_string('MewTwo : What...what are you trying to say???'),
    write(Name), write(' : '), type_string('a mere lowlife like you would not understand'),
    write('MewTwo : '), type_string('dont think so highly of yourself, in the end you are just a human'),
    write(Name), write(' : '), type_string('sure i am, but still'), sleep(0.5), nl , nl,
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
    credits.
    
ask_to_set_party:-
    write('Set your FINAL party!'), nl,
    retractall(party(_, _, _)),
    choose.

start_mewtwo_battle :- 
    clear,
    showbag,
    ask_to_set_party,
    buff_party,
    chooseActive(Continue),
    (
        Continue =:= 0 ->
            type_string('You have no Pokemon left to fight...'), nl,
            fail
        ;
        type_string('YOU HAVE ENTERED A BATTLE WITH MEWTWO'), nl,
        type_string('GET READY CAUSE IT\'S GOING TO BE LIT!!!'), nl,
        retract(battleStatus(_)),
        assertz(battleStatus(1)),
        retractall(enemyPokemon(_, _, _, _, _)),
        assertz(enemyPokemon(mewtwo, 250, 300, 250, 20)),
        startbattle,
        !
    ).

buff_party :-
    buff_pokemon(1),
    buff_pokemon(2),
    buff_pokemon(3),
    buff_pokemon(4).

buff_pokemon(Idx) :-
    party(Idx, [Name, HP, ATK, DEF, Level], Exp),
    NewHP is HP + 50,
    NewATK is ATK + 50,
    NewDEF is DEF + 50,
    retract(party(Idx, _, _)),
    assertz(party(Idx, [Name, NewHP, NewATK, NewDEF, Level], Exp)).

buff_pokemon(_) :- !.  