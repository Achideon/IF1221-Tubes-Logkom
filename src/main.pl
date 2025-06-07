:- dynamic(game_started/0).
:- dynamic(clear/0).
:- dynamic(init_inventory/2).
:- dynamic(player_name/1).
:- initialization(main).
:- include('battle.pl').
:- include('map.pl').
:- include('facts.pl').
:- include('inventory.pl').
:- include('ascii.pl').
:- include('mewtwo.pl').
:- include('helpermain.pl').


% ==== START GAME ====
main :- start_game.

quit :- retractall(game_started), nl, nl, 
        clear,
        ascii_quit, nl,
        write('Thank you for playing our game!'), nl,
        halt.

start_game :-
    clear,
    loading, nl, nl,
    write('Do you want to skip the story and go straight to gameplay? (yes/no).'), nl,
    write('> '),
    read(SkipChoice),
    ( SkipChoice = yes ->
        skip1
    ; SkipChoice = no ->
        story1
    ;
        catch(call(Command), _ , (type_string('Command Tidak dikenali.'), nl
            )
    ),
        fail
    ).



help :-
    write(' +-----------------------------------------+'), nl,
    write(' |             Commands available          |'), nl,
    write(' +-----------------------------------------+'), nl,
    write(' |               # start_game.             | '), nl,
    write(' |               # showmap.                |'), nl,
    write(' |               # showbag                 |'), nl,
    write(' |               # moveLeft.               |'), nl,
    write(' |               # moveRight.              |'), nl,
    write(' |               # moveTop.                |'), nl,
    write(' |               # moveDown.               |'), nl,
    write(' |               # setparty.               |'), nl,
    write(' |               # infoparty.              |'), nl,
    write(' |               # battle.                 |'), nl,
    write(' |               # run.                    |'), nl,
    write(' |               # catch.                  |'), nl,
    write(' |               # help.                   |'), nl,
    write(' |               # quit.                   |'), nl,
    write(' +-----------------------------------------+'), nl.


showmap :- infomap.

init_inventory(P1, P2) :-
    \+ inv(_),
    pokemon(P1, Rarity, Tipe, LevelAwal, HP1, Attack, Defence, EvolusiLevel, Evolusike, Skill1, Skill2),
    pokemon(P2, Rarity2, Tipe2, LevelAwal2, HP2, Attack2, Defence2, EvolusiLevel2, Evolusike2, Skill12, Skill22),
    assertz(inv([[pokeball,P1 ,HP1,Attack,Defence,1,0], [pokeball,P2, HP2,Attack2,Defence2,1,0],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-],[pokeball,-,-,-,-,-,-]])).

showbag :- printTas.

game_loop :-
    write('> '),
    read(Command),
    (
        catch(call(Command), error(_, _), (
            type_string('Command menyebabkan error!'), nl
        ))
    ->  true
    ;   type_string('Command Tidak dikenali.'), nl
    ),
    game_loop.



story1 :-
    start_map, clear,
    ascii_morning, sleep(2),
    type_string('woah, its morning already?'), clear,
    type_string('YOOOSHHH, i cant believe this day has finally came!'), clear,
    type_string('My first day as being a pokemon trainer!'),
    type_string('I need to see professor Oak as soon as possible!'),
    type_string('But first, let me take a shower'),
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), nl, clear, nl,
    building, sleep(3), clear, 
    type_string('Professor Oak!'),
    ascii_professoroak, nl,
    write('Professor Oak :'), type_string(' Oh hi there young fellow! may i ask, who you might be?'),
    write('Name :  '),
    read(Name), assertz(player_name(Name)),clear,
    ascii_professoroak, nl,
    write('Professor Oak : '), write('Hi '), write(Name), write('!'), nl, sleep(2),
    type_string('Welcome to POKEMON!'), nl, clear, nl, nl,
    ascii_logo, sleep(3), clear, 
    \+ game_started,
    assertz(game_started),
    ascii_professoroak, nl,
    write('Professor Oak : '), type_string('before you start, pick 2 pokemons for your starters!'),
    nl, type_string('STARTER POKEMONS!'),
    commons(CommonPokemons),
    print_list(CommonPokemons),
    write('Select your first starter Pokemon! (input ends with.) : '),
    read(Starter1),
    commons(CommonList),
    member(Starter1, CommonList),
    delete(CommonList, Starter1, Remaining),
    print_list(Remaining),
    write('Select your second starter Pokemon! (input ends with.) : '),
    read(Starter2),
    member(Starter2, Remaining),
    init_inventory(Starter1, Starter2), nl, clear,
    ascii_professoroak, nl, 
    write('Professor Oak : '), type_string('Now that you have all your starter pokemons, let me explain WHAT is Pokemon.'),
    write('Professor Oak : '), type_string('Pokemons are objects that humans can bond with and train to help them in various ways'),
    type_string('including battling and exploration'),
    write(Name),write(' : '), type_string('objects? dont you mean creatures? I mean they are the same as we are, no?'),
    write('Professor Oak : '), type_string('Oh dont be silly young lad, do you really expect us, humans, are in the same level as them?'),
    write('Professor Oak : '), type_string('They are just tools! to help us in our daily life!'),
    write(Name), write(' :'), 
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), nl, 
    write(Name), write(' : '), type_string('(That is a bit odd coming from the professor, I thought he was more. . .caring)'),
    write(Name), write(' : '), type_string('(Oh well, i dont really care that much)'),
    write(Name), write(' : '), type_string('Lets cut to the chase, how do we battle?'),
    write('Professor Oak : '), type_string('Woah lets slow down there kid, there is no need for us to rush things ha ha ha'),
    write(Name), write(' : '), type_string('What...what do you mean?'),
    write('Professor Oak : '), type_string('I mean there are a lot of things you need to learn before you start battling other pokemons...'), sleep(1),
    write(Name), write(' : '), type_string('what?'), ascii_mad, nl, sleep(0.5),
    write(Name), write(' : '), type_string('what do you mean? are you saying that im. . . weak?'), clear, nl, nl,
    ascii_confused, nl,
    write('Professor Oak : '), type_string('NO NOOO, not at all! Im just saying that youre still new to this and you still have a lot of things to master, before you start battling!'),
    write('Professor Oak : '), type_string('I didnt mean any offense at all!'),
    write(Name), write(' : '), type_string('nah, screw this youre the same as the others'),
    write(Name), write(' : '), type_string('Im getting out of here! i will learn everything by myself!'),
    ascii_exit, clear, sleep(1), clear, 
    type_string('* slams door *'), clear,
    type_string('* Running. . . . . * ' ), clear, 
    type_string(' * trips on a branch *'), sleep(2), clear,
    write(Name), write(' : '), type_string('UGHHHHHH, WHAT AM I THINKING!!!'),
    write(Name), write(' : '), type_string('I CANT DO THIS ALL BY MYSELF'),
    write('?????? : '), type_string('HIHIHIHIHI, seems to me that somebody needs help :3'),
    write(Name), write(' : '), type_string('WHAT THE?! WHO ARE YOUU???'),
    write('?????? : '), write(' : '), type_string('IT IS I, the one and only true companion, spawning from the depths of hell!'), sleep(1),
    ascii_froggy, nl,
    write('Froggy : '), write(' : '), type_string('FROGYY :33'),
    write('Froggy : '), write(' : '), type_string('now then, what asistance that you might need human?'),
    write(Name), write(' : '), type_string('You seem you know your stuff little frog, hmmmm'),
    write(Name), write(' : '), type_string('(Maybe I should take the frogs offer, i mean...I need help too)'),
    write(Name), write(' : '), type_string('Okay then little frog, ill take your offer, tell me everything i need to know about POKEMON!'),
    write('Froggy : '), write(' : '), type_string('HAI, WAKARIMASHITA!! :3'),
    write('Froggy : '), type_string('Okay, try moving in any direction!'),
    write('to move left, type moveLeft!'),nl,
    write('to move Right, type moveRight!'), nl,
    write('to move Up, type moveTop!'),nl,
    write('to move Down, type moveDown'),nl, nl,
    write('> '),
    read(Command),
    write('Froggy : '), type_string('Nice, well that is pretty much it for movements'),
    write('Froggy : '), type_string('etoo. . .'), sleep(3),
    write('Froggy : '), type_string('Well I guess that is it !'),
    write(Name), write(' : '), type_string('what?'),
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), nl, clear, nl,
    ascii_zelda, nl,
    write(Name), write(' : '), type_string('WHATTTTTTT????'),
    write(Name), write(' : '), type_string('what do you mean that\'s pretty much it???? at least give me something that i dont know you frog!'),
    write('Froggy : '), type_string('well, you did said that you\'ll do everything by yourself, right?'),
    write(Name), write(' : '), type_string('i mean. . . you\'re not wrong but still, you said that you would help me with everything :/'),
    write('Froggy : '), write(' : '), type_string('HA HA HA, I guess you\'re right!'),
    write('Froggy : '), write(' : '), type_string('hmmm, try typing "showmap."'),
    write('> '),
    read(Command1),
    showmap,nl,
    write(Name), write(' : '), type_string('WOAH! that\'s what I\'m talking about!'),
    write('Froggy : '), type_string('hehehehe, if you look at the map, you can see there are 3 different types of tiles!'),
    write('Froggy : '), type_string('The first one being the "#" and that\'s grass, you can interact with the grass if there\'s an item or a pokemon in the grass!'),
    write('Froggy : '), type_string('Next is "C" and that\'s a common pokemon'),
    write('Froggy : '), type_string('Lastly, there are "." and that\'s just an empty tile'),
    write(Name), write(' : '), type_string('how do i get in battle with pokemons?'),
    write('Froggy : '), type_string('Well, when encountering a wild pokemon you have 3 ways to interact with them!'),
    write('Froggy : '), type_string('you can either battle, catch, or run!'),
    write('Froggy : '), type_string('Catch them? how do I do it?'),
    write('Froggy : '), type_string('Don\'t you have pokeballs on you?'),
    write(Name),write(' : '), type_string('. . .HUH?'),
    write(Name), write(' : '), type_string('What\'s a pokeball??'),
    write('Froggy : '), type_string('A pokeball is an item that enables you to tame pokemons, so you can use them to battle pokemons!'),
    write('Froggy : '), type_string('Didn\'t professor Oak gave you 2 starter pokemons?'),
    write(Name), write(' : '), type_string('Oh yeah, i forgot about dat doe'),
    write('Froggy : '), write(' : '), type_string('Hmmm, I guess that\'s ACTUALLY pretty much it, if you need any help just type "help."'),
    write('Froggy : '), write(' : '), type_string('Goodluck!'),
    ascii_goodluck, sleep(3), nl, nl,
    assertz(story1shown(false)),
    assertz(endbattle(false)),
    game_loop.

skip1 :-
    clear,nl, nl,
    \+ game_started,
    ascii_logo,
    assertz(game_started),
    write('Enter your name: '), read(Name), assertz(player_name(Name)),
    commons(CommonPokemons),
    print_list(CommonPokemons),
    write('Select your first starter Pokemon: '),
    read(Starter1),
    member(Starter1, CommonPokemons),
    delete(CommonPokemons, Starter1, Remaining),
    print_list(Remaining),
    write('Select your second starter Pokemon: '),
    read(Starter2),
    member(Starter2, Remaining),
    init_inventory(Starter1, Starter2),
    clear,
    start_map,
    write('You can now move!'), nl,
    write('Type help. for list of commands.'), nl,
    assertz(story1shown(false)),
    assertz(endbattle_done(false)),
    game_loop.


story2 :-
    player_name(Name),
     clear, nl, nl,
     write(Name), write(' : '), type_string('Okay I think im getting a hang of this'),
     write(Name), write(' : '), type_string('I think I finally get it, why a lot of my relatives chose to be pokemon trainers'),
     write(Name), write(' : '), type_string('I wish they could see me now. . .'),
     clear,
     sleep(1), write('.'), flush_output,
     sleep(1), write('.'), flush_output,
     sleep(1), write('.'), flush_output,
     sleep(1), write('.'), nl, clear, nl,
     type_string('=== BACKSTORY UNLOCKED! ==='),
     ascii_fire, sleep(3),
     write(Name), write(' : '), type_string('Mom?'),
     write(Name), write(' : '), type_string('Dad?'),
     write(Name), write(' : '), type_string('Grandpa?'),
     write(Name), write(' : '), type_string('Where are you guys?'),
     type_string('* Crying *'), clear,
     showmap,
     game_loop.


