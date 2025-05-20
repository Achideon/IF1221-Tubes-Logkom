%MAP 

/*Facts*/
/*pokemon(POKEMON, RARITY, TYPE)*/

/*Commons*/
    commons([charmander, squirtle, pidgey, charmeleon, wartortle]).
    pokemon(charmander, common, fire).
    pokemon(squirtle, common, water).
    pokemon(pidgey, common, flying).
    pokemon(charmeleon, common, fire).
    pokemon(wartortle, common, water).
/*Rares*/
    % rares([pikachu, geodude]).
    pokemon(pikachu, rare, electric).
    pokemon(geodude, rare, rock).
/*Epic*/
    % epics([snorlax]).
    pokemon(snorlax, epic, normal).
/*Legendary*/
    % legendary([articuno]).
    pokemon(articuno, legendary, ice).
/*stats(POKEMON, HP, ATK, DEF).*/
    stats(charmander, 35, 15, 10).
    stats(squirtle, 40, 12, 15).
    stats(pidgey, 30, 14, 10).
    stats(pikachu, 30, 16, 10).
    stats(geodude, 30, 20, 25).
    stats(snorlax, 70, 30, 20).
    stats(articuno, 60, 28, 35).
/*pokemon_skills(POKEMON, BASESKILL, EVOSKILL).*/
    pokemon_skills(charmander, scratch, ember).
    pokemon_skills(squirtle, tackle, water_gun).
    pokemon_skills(pidgey, tackle, gust).
    pokemon_skills(charmeleon, ember, fire_spin).
    pokemon_skills(wartortle, water_gun, bubble).
    pokemon_skills(pikachu, thunder_shock, quick_attack).
    pokemon_skills(geodude, tackle, rock_throw).
    pokemon_skills(snorlax, tackle, rest).
    pokemon_skills(articuno, gust, ice_shard).
/*evolusi(POKEMON, EVOLUSI, LEVELMIN).*/
    evolusi(charmander, charmeleon, 16).
    evolusi(squirtle, wartortle, 16).
/*skill(NAME, TYPE, POWER).*/
    skill(tackle, normal, 35).
    skill(scratch, normal, 35).
    skill(ember, fire, 40).
    skill(water_gun, water, 40).
    skill(gust, flying, 30).
    skill(fire_spin, fire, 35).
    skill(bubble, water, 30).
    skill(thunder_shock, electric, 40).
    skill(quick_attack, normal, 30).
    skill(rock_throw, rock, 50).
    skill(rest, normal, 0). 
    skill(ice_shard, ice, 40).
/*efektivitas(TYPE, EFFECTIVE, NOT_EFFECTIVE).*/
    efektivitas(fire, [ice], [water, rock, fire]).
    efektivitas(water, [fire, rock], [electric, water]).
    efektivitas(electric, [water, flying], [electric, rock]).
    efektivitas(flying, [], [electric, rock, ice]).
    efektivitas(rock, [fire, flying, ice], [water, rock]).
    efektivitas(ice, [flying], [water, rock, fire, ice]).
    efektivitas(normal, [], [rock]).
/**/

/*Rules*/
/*Map Utils*/
row_empty(['.', '.', '.', '.', '.', '.', '.', '.']). 
grasstile(['.', '#']).
playertile(['.', 'P', '.', '.', '.', '.', '.']).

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

place_tiles(Map, [], Map, _, _, _).  
place_tiles(MapIn, _, MapOut, TileCount, _, _):- 
    TileCount =< 0, !,
    MapOut = MapIn.
place_tiles(MapIn, [(X, Y)|T], MapOut, TileCount, Tiles, PickedTiles):-
    random_member(RandomVal, Tiles),
    set_cell(MapIn, X, Y, RandomVal, MapMid), 
    (RandomVal = PickedTiles -> NewTileCount is TileCount - 1; NewTileCount is TileCount),  
    place_tiles(MapMid, T, MapOut, NewTileCount, Tiles, PickedTiles). 

random_member(Item, List) :-
    length(List, Len),
    Len > 0,
    random(0, Len, Index),
    nth0(Index, List, Item).

random_order([], []).
random_order(List, [Row|Rest]) :-
    random_member(Row, List),
    delete(List, Row, RestList),
    random_order(RestList, Rest).

print_map([]).
print_map([Row|Rest]) :-
    print_row(Row), nl,
    print_map(Rest).

print_row([]).
print_row([H|T]) :-
    write(H), write(' '),
    print_row(T).

/*Turn Utils*/
find_player(Map, X, Y):-
    nth1(X, Map, Row),
    nth1(Y, Row, 'P').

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

    set_cell(Map, Row, Col, CurrTile, NewMap),
    get_cell(Map, NewRow, NewCol, Val),
    set_cell(NewMap, NewRow, NewCol, 'P', MapOut),
    NewMovesLeft is MovesLeft - 1,

    retractall(player_pos(_, _)),
    retractall(curr_map(_)),
    retractall(move_left(_)),
    retractall(curr_tile(_)),

    assertz(player_pos(NewRow, NewCol)),
    assertz(curr_map(MapOut)),
    assertz(move_left(NewMovesLeft)),
    assertz(curr_tile(Val)),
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
    write('You have '), write(MovesLeft), write(' moves remaining!'), nl,
    print_map(Map),
    print_divider.

/*QOL utils*/
print_divider:-
    write('----------------'), nl.

print_list([]).
print_list([H|T]) :-
    write(', '), write(H), nl,
    print_list(T).

/*Dynamic Variabes*/
:- dynamic(curr_map/1).
:- dynamic(pokemon_tile/3).
:- dynamic(curr_tile/1).
:- dynamic(player_pos/2).
:- dynamic(move_left/1).

start:-
    write('What is your name (input ends with.) : '),
    read(Name),
    write('Hi '), write(Name), write('!'), nl,

    gen_map(Map),
    gen_coord(Coords),
    random_order(Coords, ShuffledGrass),  
    random_order(Coords, ShuffledPlayer),

    grasstile(Grass),
    playertile(PlayerTile),
    place_tiles(Map, ShuffledGrass, MapGrass, 32, Grass, '#'),
    place_tiles(MapGrass, ShuffledPlayer, RandMap, 1, PlayerTile, 'P'),
    find_player(RandMap, PX, PY),

    assertz(curr_tile('.')),
    assertz(curr_map(RandMap)),
    assertz(player_pos(PX, PY)),
    assertz(move_left(20)),  

    infomap,

    nl, write('STARTER POKEMONS!'), nl,
    commons(CommonPokemons),
    print_list(CommonPokemons),
    write('Select your first starter Pokemon! (input ends with.) : ').


