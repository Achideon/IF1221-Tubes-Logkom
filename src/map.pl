
/*================== MAP =================*/
:- include('facts.pl').

/*Facts*/
pokemons([pikachu, geodude, snorlax, articuno]).
commons([charmander, squirtle, pidgey]).
rares([pikachu, geodude]).
epics([snorlax]).
legendary([articuno]).

/*Rules*/
/*Map Utils*/
row_empty([' . ', ' . ', ' . ', ' . ', ' . ', ' . ', ' . ', ' . ']). 
grasstile([' # ']).
playertile([' . ', ' P ', ' . ', ' . ', ' . ', ' . ', ' . ']).
commontile([' C ']).

/*Dynamic Variabes*/
:- dynamic(curr_map/1).
:- dynamic(pokemon_tile/3).
:- dynamic(curr_tile/1).
:- dynamic(player_pos/2).
:- dynamic(move_left/1).
:- dynamic(spawn_list/1).
:- dynamic(pokemon_to_fight/2).

gen_map(Map):-
    row_empty(R1),
    row_empty(R2),
    row_empty(R3),
    row_empty(R4),
    row_empty(R5),
    row_empty(R6),
    row_empty(R7),
    row_empty(R8),
    Map = [R1, R2, R3, R4, R5, R6, R7, R8].

get_cell(Map, X, Y, Val):- 
    nth1(X, Map, Row),
    nth1(Y, Row, Val).

set_cell(Map, X, Y, NewVal, NewMap) :-  
    nth1(X, Map, Row),
    replace(Row, Y, NewVal, NewRow),
    replace(Map, X, NewRow, NewMap).

replace([_|T], 1, X, [X|T]).
replace([H|T], I, X, [H|R]) :-
    I > 1,
    I1 is I - 1,
    replace(T, I1, X, R).

gen_coord(Coords) :-
    findall((X, Y), (between(1, 8, X), between(1, 8, Y)), Coords).

place_tiles(Map, [], Map, _, _, _, []).
place_tiles(MapIn, _, MapOut, TileCount, _, _, []) :- 
    TileCount =< 0, !,
    MapOut = MapIn.
place_tiles(MapIn, [(X, Y)|T], MapOut, TileCount, Tiles, PickedTiles, []) :-
    random_member(RandomVal, Tiles),
    (
        PickedTiles = ' C ',
        RandomVal = ' C ' ->
            commons(CommonList),
            random_member(CommonPokemon, CommonList),
            assertz(pokemon_tile(X, Y, CommonPokemon)),
            write('Placed Pokemon at ('), write(X), write(','), write(Y), write('): '), write(CommonPokemon), nl
        ; true
    ),
    set_cell(MapIn, X, Y, RandomVal, MapMid),
    (RandomVal = PickedTiles -> NewTileCount is TileCount - 1 ; NewTileCount is TileCount),
    place_tiles(MapMid, T, MapOut, NewTileCount, Tiles, PickedTiles, []).
place_tiles(MapIn, [(X, Y)|T], MapOut, TileCount, Tiles, PickedTiles, [Poke|RestSpawn]) :-
    random_member(RandomVal, Tiles),
    (
        PickedTiles = ' # ',
        RandomVal = ' # ' ->
            assertz(pokemon_tile(X, Y, Poke)),
            write('Placed Pokemon at ('), write(X), write(','), write(Y), write('): '), write(Poke), nl
    ;   true
    ),
    set_cell(MapIn, X, Y, RandomVal, MapMid),
    (RandomVal = PickedTiles -> NewTileCount is TileCount - 1 ; NewTileCount is TileCount),
    place_tiles(MapMid, T, MapOut, NewTileCount, Tiles, PickedTiles, RestSpawn).

gen_spawn_list(SpawnList) :-
    rares(RareList),
    epics(EpicList),
    legendary(LegendaryList),
    random_member(R1, RareList),
    random_member(R2, RareList),
    random_member(R3, RareList),
    random_member(R4, RareList),
    random_member(R5, RareList),
    random_member(E1, EpicList),
    random_member(E2, EpicList),
    random_member(E3, EpicList),
    random_member(L1, LegendaryList),
    append([R1,R2,R3,R4,R5,E1,E2,E3,L1], [], SpawnList).

random_member(Item, List) :-
    length(List, Len),
    Len > 0,
    random(0, Len, Index),
    nth0(Index, List, Item).

show_all_pokemon_tiles :-
    findall((X,Y,P), pokemon_tile(X,Y,P), List),
    print_list(List).

random_order([], []).
random_order(List, [Row|Rest]) :-
    random_member(Row, List),
    delete(List, Row, RestList),
    random_order(RestList, Rest).

print_map(Map) :-
    print_map(Map, 1).  

print_map([], _).
print_map([Row|Rest], Count) :-
    print_divider,
    write(Count), write(' |'),
    print_row(Row), nl,
    NewCount is Count + 1,
    print_map(Rest, NewCount).

print_row([]).
print_row([H|T]) :-
    write(H), write('|'), write(''),
    print_row(T).

/*Turn Utils*/
find_player(Map, X, Y):-
    nth1(X, Map, Row),
    nth1(Y, Row, ' P ').

moveRight:- move(0, 1).
moveLeft:- move(0, -1).
moveTop:- move(-1, 0).
moveDown:- move(1, 0).

move(X, Y) :-
    move_left(MovesLeft),
    player_pos(Row, Col),
    curr_map(Map),
    curr_tile(CurrTile),

    NewRow is Row + X,
    NewCol is Col + Y,

    between(1, 8, NewRow),
    between(1, 8, NewCol),

    set_cell(Map, Row, Col, CurrTile, Map1),
    get_cell(Map, NewRow, NewCol, NewTile),
    set_cell(Map1, NewRow, NewCol, ' P ', MapOut),
    NewMovesLeft is MovesLeft - 1,

    retractall(player_pos(_, _)),
    retractall(curr_map(_)),
    retractall(move_left(_)),
    retractall(curr_tile(_)),

    assertz(player_pos(NewRow, NewCol)),
    assertz(curr_map(MapOut)),
    assertz(move_left(NewMovesLeft)),
    assertz(curr_tile(NewTile)),

    (
        NewTile == ' # ',
        pokemon_tile(NewRow, NewCol, PokemonToFight) ->
            pokemon(PokemonToFight, _, _, _, HP, _, _, _, _),
            assertz(pokemon_to_fight(PokemonToFight, HP)),
            write('You encountered a wild '), write(PokemonToFight), write('!'), nl
    ;   true
    ),

    infomap.

move(_, _) :-
    infomap,
    write('Cannot move in that direction!'), nl.

infomap :-
    curr_map(Map),
    player_pos(Row, Col),
    move_left(MovesLeft),
    print_divider,
    % write('You are now at '), write((Row, Col)), write('!'), nl,
    write('    You have '), write(MovesLeft), write(' moves remaining!'), nl,
    write('    1   2   3   4   5   6   7   8'), nl,
    print_map(Map),
    print_divider.

/*QOL utils*/
print_divider:-
    write('----------------------------------'), nl.

print_list([]).
print_list([H|T]) :-
    write(', '), write(H), nl,
    print_list(T).

start:-
    write('What is your name (input ends with.) : '),
    read(Name),
    write('Hi '), write(Name), write('!'), nl,

    gen_map(Map),
    gen_coord(Coords),
    random_order(Coords, ShuffledGrass),  
    random_order(Coords, ShuffledPlayer),
    random_order(Coords, ShuffledCommon),
    gen_spawn_list(SpawnList),
    assertz(spawn_list(SpawnList)),

    grasstile(Grass),
    playertile(PlayerTile),
    commontile(CommonTile),
    place_tiles(Map, ShuffledCommon, MapCommon, 10, CommonTile, ' C ', []),  
    place_tiles(MapCommon, ShuffledGrass, MapGrass, 32, Grass, ' # ', SpawnList),
    place_tiles(MapGrass, ShuffledPlayer, RandMap, 1, PlayerTile, ' P ', []),
    find_player(RandMap, PX, PY),

    assertz(curr_tile(' . ')),
    assertz(curr_map(RandMap)),
    assertz(player_pos(PX, PY)),
    assertz(move_left(20)),  

    infomap,

    nl, write('STARTER POKEMONS!'), nl,
    commons(CommonPokemons),
    print_list(CommonPokemons),
    write('Select your first starter Pokemon! (input ends with.) : ').

