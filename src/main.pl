:- dynamic(game_started/0).
:- include('map.pl').
:- include('facts.pl').
:- include('inventory.pl').
:- include('battle.pl')

% ==== START GAME ====
start_game :-
    nl,
    nl,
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
    write('Game started successfully!'), nl.


help :-
    write('Commands available:'), nl,
    write('- start_game.'), nl,
    write('- showmap.'), nl,
    write('- moveLeft. / moveRight. / moveTop. / moveDown.'), nl,
    write('- help.'), nl.

ascii_logo :-
    write('██████╗  ██████╗ ██╗  ██╗███████╗███╗   ███╗ ██████╗ ███╗   ██╗'), nl,
    write('██╔══██╗██╔═══██╗██║  ██║██╔════╝████╗ ████║██╔═══██╗████╗  ██║'), nl,
    write('██████╔╝██║   ██║██████╔╝█████╗  ██╔████╔██║██║   ██║██╔██╗ ██║'), nl,
    write('██╔═══╝ ██║   ██║██╔══██║██╔══╝  ██║╚██╔╝██║██║   ██║██║╚██╗██║'), nl,
    write('██║     ╚██████╔╝██║  ██║███████╗██║ ╚═╝ ██║╚██████╔╝██║ ╚████║'), nl,
    write('╚═╝      ╚═════╝ ╚═╝  ╚═╝╚══════╝╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═══╝'), nl,
    nl,
    write('                    G N U   V E R S I O N'), nl,
    nl,
    write('                  ©1995-1998 GAME FREAKY inc.'), nl, nl.



showmap :- infomap.
