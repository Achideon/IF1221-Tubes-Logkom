:- dynamic(game_started/0).
:- dynamic(clear/0).
:- dynamic(init_inventory/2).
:- initialization(main).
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
    loading, clear, nl, nl, nl , nl,
    ascii_logo,
    \+ game_started,
    assertz(game_started),
    start,  
    nl, write('STARTER POKEMONS!'), nl,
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
    init_inventory(Starter1, Starter2),
    write('Game started successfully!'), nl.


help :-
    write('Commands available:'), nl,
    write('- start_game.'), nl,
    write('- showmap.'), nl,
    write('- moveLeft. / moveRight. / moveTop. / moveDown.'), nl,
    write('- help.'), nl,
    write('- quit.'), nl,
    write('- save'), nl.


showmap :- infomap.

init_inventory(P1, P2) :-
    \+ inv(_),
    pokemon(P1, Rarity, Tipe, LevelAwal, HP1, Attack, Defence, EvolusiLevel, Evolusike, Skill1, Skill2),
    pokemon(P2, Rarity2, Tipe2, LevelAwal2, HP2, Attack2, Defence2, EvolusiLevel2, Evolusike2, Skill12, Skill22),
    assertz(inv([[pokeball,P1 ,HP1,Attack,Defence,1], [pokeball,P2, HP2,Attack2,Defence2,1],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-],[pokeball,-, -,-,-,-]])).

showbag :- printTas.