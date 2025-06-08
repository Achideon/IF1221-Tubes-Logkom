/*================== MAP =================*/
:- include('inventory.pl').
:- include('helpermain.pl').

/*Facts*/
pokemons([pikachu, geodude, snorlax, articuno]).
commons([charmander, squirtle, pidgey]).
rares([pikachu, geodude]).
epics([snorlax]).
legendary([articuno]).

pokemon(charmander, common, fire, 5, 35, 15, 10, 15, charmeleon).
pokemon(squirtle, common, water, 5, 40, 12, 15, 15, wartortle).
pokemon(pidgey, common, flying, 5, 30, 14, 10, 0, none).
pokemon(charmeleon, common, fire, 16, 45, 16, 11, 0, none).
pokemon(wartortle, common, water, 16, 50, 13, 16, 0, none).
pokemon(pikachu, rare, electric, 5, 30, 16, 10, 0, none).
pokemon(geodude, rare, rock, 5, 30, 20, 25, 0, none).
pokemon(snorlax, epic, normal, 5, 70, 30, 20, 0, none).
pokemon(articuno, legendary, ice, 5, 60, 28, 35, 0, none).
pokemon(mewtwo, legendary, psychic, 20, 250, 300, 250, 0, none).

hp(charmander, 35).
hp(squirtle, 40).
hp(pidgey, 30).
hp(charmeleon, 45).
hp(wartortle, 50).
hp(pikachu, 30).
hp(geodude, 30).
hp(snorlax, 70).
hp(articuno, 60).
hp(mewtwo, 250).

drop_chance(common, 40).
drop_chance(rare, 30).
drop_chance(epic, 25).
drop_chance(legendary, 20).

quest([['Collect 4 Item!', 1], ['Catch 4 New Pokemons!', 2], ['Move 5 Times!', 3], ['Defeat 3 Wild Pokemons!', 4]]).
/*Rules*/
/*Map Utils*/
row_empty([' . ', ' . ', ' . ', ' . ', ' . ', ' . ', ' . ', ' . ']). 
grasstile([' # ']).
playertile([' █ ']).
commontile([' C ']).
poke_center([' H ']).
sidequest([' ! ']).

/*Dynamic Variabes*/
:- dynamic(curr_map/1).
:- dynamic(pokemon_tile/3).
:- dynamic(curr_tile/1).
:- dynamic(player_pos/2).
:- dynamic(move_left/1).
:- dynamic(spawn_list/1).
:- dynamic(pokemon_to_fight/2).
:- dynamic(encountered/1).
:- dynamic(enemylevel/1).
:- dynamic(partyIdx/1).
:- dynamic(battleStatus/1).
:- dynamic(pokemonInBag/1).
:- dynamic(pokeheal/1).
:- dynamic(qcount/1).
:- dynamic(active_quest/2).
:- dynamic(quest_progress/2).
:- dynamic(firstenc/1).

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
gen_pokemon([(X, Y)|T]):-
    assertz(pokemon_tile(X, Y, '_')).

place_tiles(Map, [], Map, _, _, _, []).
place_tiles(MapIn, _, MapOut, TileCount, _, _, []) :- 
    TileCount =< 0, !,
    MapOut = MapIn.
place_tiles(MapIn, [(X, Y)|T], MapOut, TileCount, Tiles, PickedTiles, []) :-
    random_member(RandomVal, Tiles),
     (
        PickedTiles = ' █ ',
        RandomVal = ' █ ' ->
            retractall(pokemon_tile(X, Y, _))
            % write('Placed empty tile at ('), write(X), write(','), write(Y), write('): '), write('_'), nl
        ; true
    ),
    (
        PickedTiles = ' H ',
        RandomVal = ' H ' ->
            retractall(pokemon_tile(X, Y, _))
            % write('Placed empty tile at ('), write(X), write(','), write(Y), write('): '), write('_'), nl
        ; true
    ),
    (
        PickedTiles = ' C ',
        RandomVal = ' C ' ->
            commons(CommonList),
            random_member(CommonPokemon, CommonList),
            assertz(pokemon_tile(X, Y, CommonPokemon))
            % write('Placed Pokemon at ('), write(X), write(','), write(Y), write('): '), write(CommonPokemon), nl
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
            assertz(pokemon_tile(X, Y, Poke))
            % write('Placed Pokemon at ('), write(X), write(','), write(Y), write('): '), write(Poke), nl
        ; true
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

choose_options:-
    write('- Battle!'), nl,
    write('- Catch (Chance)'), nl,
    write('- Run'), nl.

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
    print_divider_map,
    print_col,
    write('║ '), write(Count), write(' |'),
    print_row(Row), write(' ║'), nl,
    print_col,
    NewCount is Count + 1,
    print_map(Rest, NewCount).

print_row([]).
print_row([H|T]) :-
    write('  '), write(H), write('  |'),
    print_row(T).

/*Turn Utils*/
find_player(Map, X, Y):-
    nth1(X, Map, Row),
    nth1(Y, Row, ' █ ').

moveRight:- move(0, 1).
moveLeft:- move(0, -1).
moveTop:- move(-1, 0).
moveDown:- move(1, 0).

choose :-
    inv(Inventory),
    count_pokemon(Inventory, Count),
    (
        Count >= 4 ->
            NewCount is 4
        ;
            NewCount is Count
    ),
    choosePokemon([], 0, NewCount).

choosePokemon(Chosen, Max, Max) :-
    reverse(Chosen, Party),
    retract(partyIdx(_)),
    assertz(partyIdx(Party)),
    write('Party chosen: '), write(Party), nl,
    makeParty(Party, 1), !.

choosePokemon(Chosen, Count, Max) :-
    Next is Count + 1,
    inv(Inventory),
    count_pokemon(Inventory, PokeCount),
    write('Choose the index of the '), write(Next), write('th pokemon to enter party (1-40): '),
    read(Idx),
    (
        integer(Idx), Idx >= 1, Idx =< PokeCount ->
            ( 
            check_dupe_index(Idx, Chosen, true) ->
            write('Duplicate index, choose another.'), nl,
                choosePokemon(Chosen, Count, Max)
                ;
                choosePokemon([Idx|Chosen], Next, Max)
            )
        ;
        write('Invalid input. Enter an integer between 1 and 40.'), nl,
        choosePokemon(Chosen, Count, Max)
    ).
printParty(Count):-
    \+party(Count, [Pokemon1, _, _, _, _], _),!.
printParty(Count):-
    party(Count, [Pokemon1, HP, ATK, DEF, Level], _), Count1 is Count + 1,
    write(Count),write('. '), write(Pokemon1), 
    write(' HP: '), write(HP), 
    write(' ATK: '), write(ATK), 
    write(' DEF: '), write(DEF), 
    write(' Level: '), write(Level), nl,
    printParty(Count1),!.

chooseActive(Continue):-
    cekHidup(1, Continue), Continue is 0,!.
chooseActive(Continue):-
    write('Choose your pokemon!'), nl,
    infoParty,
    write('Choose the index of the pokemon to be active (1-4): '),
    read(Idx),
    switchParty(Idx, X),
    (
        X = 1 ->
            Continue is 1
        ;
            chooseActive(Continue)
    ),!.

check_dupe_index(Idx, [Idx|_], true) :-
    write('You already have that pokemon in your party!'), nl, !.
check_dupe_index(Idx, [_|Rest], Res) :-
    check_dupe_index(Idx, Rest, Res).
check_dupe_index(_, [], false).

count_pokemon([], 0).
count_pokemon([[pokeball, '-', _, _, _, _, _] | Rest], Count) :- 
    count_pokemon(Rest, Count).
count_pokemon([[pokeball, _, _, _, _, _, _] | Rest], Count) :- 
    count_pokemon(Rest, RestCount),
    Count is RestCount + 1.
count_pokemon([_ | Rest], Count) :- 
    count_pokemon(Rest, Count).

move(_, _) :-
    move_left(MovesLeft), MovesLeft = 0, !,
    mewtwob, fail.
move(X, Y) :-
    move_left(MovesLeft),
    player_pos(Row, Col),
    curr_map(Map),
    curr_tile(CurrTile),
    encountered(State),
    (
        State = true ->
            fail
        ; true
    ),

    ( active_quest(_, 3) -> update_quest(3) ; true ),

    NewRow is Row + X,
    NewCol is Col + Y,

    between(1, 8, NewRow),
    between(1, 8, NewCol),

    set_cell(Map, Row, Col, CurrTile, NewMap),
    get_cell(Map, NewRow, NewCol, Val),
    set_cell(NewMap, NewRow, NewCol, ' █ ', MapOut),
    NewMovesLeft is MovesLeft - 1,

    retractall(player_pos(_, _)),
    retractall(curr_map(_)),
    retractall(move_left(_)),
    retractall(curr_tile(_)),

    assertz(player_pos(NewRow, NewCol)),
    assertz(curr_map(MapOut)),
    assertz(move_left(NewMovesLeft)),
    assertz(curr_tile(Val)),
    infomap,
    heal_partial,
    (
    pokemon_tile(NewRow, NewCol, PokemonToFight) ->
    (
        PokemonToFight \= '_' ->
        hp(PokemonToFight, HP),
        random(1, 15, Pokelvl),
        retract(enemylevel(_)),
        assertz(enemylevel(Pokelvl)),
        write('You encountered a wild '), write(PokemonToFight), write(' [Lvl. '), write(Pokelvl), write('] !'), nl,
        choose_options,
        retractall(encountered(_)),
        assertz(encountered(true))
        ; true
    ); true
    ),

    curr_tile(NewTile),
    (
        NewTile = ' H ' ->
            clear,
            ascii_pokecenter, sleep(3),
            clear, 
            ascii_professoroak, nl, sleep(1),
            write('Professor Oak    : '), type_string('Well hello there, who might you-'),
            sleep(1), write('.'), flush_output,
            sleep(1), write('.'), flush_output,
            sleep(1), write('.'), flush_output,
            sleep(1), write('.'), nl, clear, nl,
            ascii_digusted, sleep(1), clear,
            write('Professor Oak    : '), type_string('why the hell are YOU here?'),
            write('Professor Oak    : '), type_string('Ugh, just type "heal." to heal all your pokemons :/')
        ;   true
    ),
    qcount(Qcount),
    (
        NewTile = ' ! ', \+ active_quest(_, _) ->
            clear,
            type_string('[NEW QUEST!]'), nl,
            quest(QList),
            random(1, 5, QIdx),
            nth1(QIdx, QList, [QLine, QID]),
            assertz(active_quest(QLine, QID)),
            assertz(quest_progress(QID, 0)),
            type_string(QLine),
            retract(curr_tile(_)),
            assertz(curr_tile(' . ')),
            NewQCount is Qcount + 1,
            retractall(qcount(_)),
            assertz(qcount(NewQCount)),
            showmap
        ;   true
    ),
    ( MovesLeft = 8 -> story2 ; true ).
move(_, _) :-
    encountered(State),
    battleStatus(Status),
    (
        State = true ->
            (Status = 1 ->
                write('You are in a battle, you can\'t move!'), nl
                ;
                write('You are encountering a pokemon, you can\'t move!'), nl,
                infomap,
                choose_options)
        ;
        infomap,
        write('Cannot move in that direction!'), nl
    ).

update_quest(QID) :-
    quest_progress(QID, N),
    N1 is N + 1,
    retract(quest_progress(QID, N)),
    assertz(quest_progress(QID, N1)),
    check_quest_completion(QID, N1).

check_quest_completion(1, N) :- N >= 4, finish_quest(1).
check_quest_completion(2, N) :- N >= 4, finish_quest(2).
check_quest_completion(3, N) :- N >= 5, finish_quest(3).
check_quest_completion(4, N) :- N >= 2, finish_quest(4).
check_quest_completion(_, _).

finish_quest(ID) :-
    active_quest(Desc, ID),
    format('[QUEST COMPLETE] ~w~n', [Desc]),
    % reward system
    retractall(active_quest(_, _)),
    retractall(quest_progress(_, _)),
    itemDrop.

battle:-
    (
        firstenc(Fenc),
        Fenc = yes ->
            setParty(1, 1),
            setParty(2, 2),
            retract(firstenc(_)),
            assertz(firstenc(no))
        ;
            true
    ),
    (
        battleStatus(Status), Status = 1 ->
        fail
        ; 
        true
    ),
    player_pos(X, Y),
    pokemon_tile(X, Y, Pokemon),
    enemylevel(Pokelvl),
    pokemon(Pokemon, _, _, _, HP, ATK, DEF, LVLEVO, EVO),
    NewATK is ATK + (1 * (Pokelvl - 1)),
    NewHP is HP + (2 * (Pokelvl - 1)),
    NewDEF is DEF + (1 * (Pokelvl - 1)),
    (
        (Pokelvl > LVLEVO, EVO \= none) ->
            NewPokeName = EVO
        ;   NewPokeName = Pokemon
    ),
    clear,
    % retract(partyIdx(_)),
    !, chooseActive(Continue),
    write('Entered a battle with '), write(Pokemon), write('!'),
    retract(battleStatus(_)),
    assertz(battleStatus(1)), 
    retractall(enemyPokemon(_, _, _, _, _)),
    assertz(enemyPokemon(Pokemon, NewHP, NewATK, NewDEF, Pokelvl)),
    startbattle,!.
battle:-
    battleStatus(Status),
    (
        Status = 1 ->
            write('You are in a battle, you can\'t catch pokemon!'), nl
        ;   
            write('What are you fighting? the air?!'), nl
    ).

catch_win:-
    player_pos(X, Y),
    pokemon_tile(X, Y, Pokemon),
    enemylevel(Pokelvl),
    pokemon(Pokemon, _, _, _, HP, ATK, DEF, LVLEVO, EVO),
    NewATK is ATK + (1 * (Pokelvl - 1)),
    NewHP is HP + (2 * (Pokelvl - 1)),
    NewDEF is DEF + (1 * (Pokelvl - 1)),
    (
    (Pokelvl > LVLEVO, EVO \= none) ->
        NewPokeName = EVO
        ;   NewPokeName = Pokemon
    ),
    insertPokemon([Pokemon,NewHP, NewATK, NewDEF, Pokelvl, 0]),
    write('You have defeated '), write(Pokemon), nl,
    ( active_quest(_, 4) -> update_quest(4) ; true ),
    ( active_quest(_, 2) -> update_quest(2) ; true ),
    write('SUCCESS!, you captured '), write(Pokemon), write(' [Lvl. '), write(Pokelvl), write('] !'), nl,
    curr_tile(CurrTile),
    (
        CurrTile = ' C '->
            retract(curr_tile(CurrTile)),
            assertz(curr_tile(' . '))
        ; true
    ),
    retract(pokemon_tile(X, Y, Pokemon)),
    retractall(encountered(_)),
    assertz(encountered(false)),
    random(1,101, DropRateItem),
    (
        DropRateItem > 25 ->
            itemDrop
        ;
            true
    ),

    infomap.

catch:-
    player_pos(X, Y),
    pokemon_tile(X, Y, Pokemon),
    pokemon(Pokemon, Rarity, _, _, _, _, _, _, _),
    drop_chance(Rarity, DropRate),
    random(0, 35, Pad),
    CatchRate = DropRate + Pad,
    (
        CatchRate > 50 ->
            enemylevel(Pokelvl),
            pokemon(Pokemon, _, _, _, HP, ATK, DEF, LVLEVO, EVO),
            NewATK is ATK + (1 * (Pokelvl - 1)),
            NewHP is HP + (2 * (Pokelvl - 1)),
            NewDEF is DEF + (1 * (Pokelvl - 1)),
            (
                (Pokelvl > LVLEVO, EVO \= none) ->
                    NewPokeName = EVO
                ;   NewPokeName = Pokemon
            ),
            insertPokemon([Pokemon,NewHP, NewATK, NewDEF, Pokelvl, 0]),
            ( active_quest(_, 2) -> update_quest(2) ; true ),
            write('SUCCESS!, you captured '), write(Pokemon), write(' [Lvl. '), write(Pokelvl), write('] !'), nl
        ; 
            write('FAILED!, '), write(Pokemon), write(' ran away!'), nl
    ),
    curr_tile(CurrTile),
    (
        CurrTile = ' C '->
            retract(curr_tile(CurrTile)),
            assertz(curr_tile(' . '))
        ; true
    ),
    retract(pokemon_tile(X, Y, Pokemon)),
    retractall(encountered(_)),
    assertz(encountered(false)).
catch:-
    write('There is no pokemon to catch here!').

run:-
    player_pos(X, Y),
    pokemon_tile(X, Y, Pokemon),
    curr_tile(CurrTile),
    (
        CurrTile = ' C '->
            retract(curr_tile(CurrTile)),
            assertz(curr_tile(' . '))
        ; true
    ),
    write('You ran, so did '), write(Pokemon), write('!'), nl,
    retract(pokemon_tile(X, Y, Pokemon)),
    retractall(encountered(_)),
    assertz(encountered(false)).
run:-
    type_string('Run?, from what?').

infomap :-
    curr_map(Map),
    player_pos(Row, Col),
    move_left(MovesLeft),
    print_divider,
    % write('You are now at '), write((Row, Col)), write('!'), nl,
    write('You have '), write(MovesLeft), write(' moves remaining!'), nl,
    write('╔═════════════════════════════════════════════════════════════════════╗'), nl,
    write('║   |   1   |   2   |   3   |   4   |   5   |   6   |   7   |   8   | ║'), nl,
    print_map(Map),
    write('║   |---------------------------------------------------------------| ║'), nl,
    write('╚═════════════════════════════════════════════════════════════════════╝'), nl.
/*QOL utils*/
print_divider:-
    write('------------------------------------------------------------------'), nl.
print_divider_map:-
    write('║   |---------------------------------------------------------------| ║'), nl.
print_col:-
    write('║   |       |       |       |       |       |       |       |       | ║'), nl.

print_list([]).
print_list([H|T]) :-
    write(', '), write(H), nl,
    print_list(T).

start_map:-
    gen_map(Map),
    gen_coord(Coords),
    gen_pokemon(Coords),
    assertz(battleStatus(0)),
    retractall(pokemon_tile(_, _, _)),
    random_order(Coords, ShuffledCoords),

    length(CommonCoords, 10), append(CommonCoords, Rest1, ShuffledCoords),
    length(GrassCoords, 32), append(GrassCoords, Rest2, Rest1),
    length(PokeCenterCoords, 1), append(PokeCenterCoords, Rest3, Rest2),
    length(PlayerCoords, 1), append(PlayerCoords, Rest4, Rest3),
    length(QuestCoords, 2), append(QuestCoords, _, Rest4),
    gen_spawn_list(SpawnList),
    assertz(encountered(false)),
    assertz(spawn_list(SpawnList)),

    grasstile(Grass),
    playertile(PlayerTile),
    commontile(CommonTile),
    sidequest(QuestTile),
    retractall(pokemon_tile(_, _, _)),
    poke_center(PokeCenterTile),
    place_tiles(Map, CommonCoords, MapCommon, 10, CommonTile, ' C ', []),  
    place_tiles(MapCommon, GrassCoords, MapGrass, 32, Grass, ' # ', SpawnList),
    place_tiles(MapGrass, PokeCenterCoords, MapPokeCenter, 1, PokeCenterTile, ' H ', []),
    place_tiles(MapPokeCenter, PlayerCoords, MapPlayer, 1, PlayerTile, ' █ ', []),
    place_tiles(MapPlayer, QuestCoords, RandMap, 2, QuestTile, ' ! ', []),
    find_player(RandMap, PX, PY),

    assertz(curr_tile(' . ')),
    assertz(curr_map(RandMap)),
    assertz(player_pos(PX, PY)),
    assertz(move_left(20)), 
    assertz(enemylevel(0)),
    assertz(pokeheal(0)),
    assertz(qcount(0)),
    assertz(firstenc(yes)),
    assertz(partyIdx([1])),
    assertz(midtriggered(0)),
    assertz(bossbattle(0)),

    infomap.