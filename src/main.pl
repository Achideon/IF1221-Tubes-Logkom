:- dynamic(game_started/0).
:- dynamic(clear/0).
:- dynamic(init_inventory/2).
:- initialization(main).
:- include('map.pl').
:- include('facts.pl').
:- include('inventory.pl').
<<<<<<< HEAD
:- include('battle.pl')
=======
:- include('ascii.pl').
:- include('mewtwo.pl').
:- include('helpermain.pl').


>>>>>>> origin/fahd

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
    hp(P1, HP1),
    hp(P2, HP2),
    assertz(inv([[pokeball, HP1, P1], [pokeball, HP2, P2]])).

showbag :- printTas.