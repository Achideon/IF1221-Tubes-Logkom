:- include('facts.pl').
:- include('inventory.pl').

:- dynamic(effect/2).
:- dynamic(defStatus/1).

:- dynamic(activePokemon/5).
:- dynamic(activeIndex/1).
:- dynamic(enemyPokemon/5).
:- dynamic(maxEnemyHP/1).
:- dynamic(maxHP/2).
:- dynamic(atklost/2).
:- dynamic(dot/3).
:- dynamic(stunChance/1).
% activePokemon(Name, HP, ATK, DEF, Level)

% enemyPokemon(Name, HP, ATK, DEF, Level)

% pokemon(Nama, Rarity, Tipe, LevelAwal, HP, Attack, Defence, EvolusiLevel, Evolusike, Skill1, Skill2).
% =================================================================
pokemon(charmander, common, fire, 5, 35, 15, 10, 15, charmeleon, scratch, ember).
pokemon(squirtle, common, water, 5, 40, 12, 15, 15, wartortle, tackle, water_gun).
pokemon(pidgey, common, flying, 5, 30, 14, 10, 0, none, tackle, gust).
pokemon(charmeleon, common, fire, 16, 45, 16, 11, 0, none, ember, fire_spin).
pokemon(wartortle, common, water, 16, 50, 13, 16, 0, none, water_gun, bubble).
pokemon(pikachu, rare, electric, 5, 30, 16, 10, 0, none, thunder_shock, quick_attack).
pokemon(geodude, rare, rock, 5, 30, 20, 25, 0, none, tackle, rock_throw).
pokemon(snorlax, epic, normal, 5, 70, 30, 20, 0, none, tackle, rest).
pokemon(articuno, legendary, ice, 5, 60, 28, 35, 0, none, gust, ice_shard).
pokemon(mewtwo, legendary, psychic, 20, 250, 300, 250, 0, none, psychic_blast, mind_shock).


% skill(NamaSkill, Tipe, Power, Efek)
% =================================================================
skillPokemon(tackle, normal, 35, none).
skillPokemon(scratch, normal, 35, none).
skillPokemon(ember, fire, 40, burn).
skillPokemon(water_gun, water, 40, none).
skillPokemon(gust, flying, 30, none).
skillPokemon(fire_spin, fire, 35, burn2).
skillPokemon(bubble, water, 30, atk_down).
skillPokemon(thunder_shock, electric, 40, paralyze).
skillPokemon(quick_attack, normal, 30, none).
skillPokemon(rock_throw, rock, 50, none).
skillPokemon(rest, normal, 0, heal_sleep).
skillPokemon(ice_shard, ice, 40, none). 
skillPokemon(psychic_blast, psychic, 200, confuse).
skillPokemon(mind_shock, psychic, 300, aoe).

% efektif(SkillType, TargetType, Modifier).
% =================================================================
efektif(fire, ice, 1.5).
efektif(fire, water, 0.5).
efektif(fire, rock, 0.5).
efektif(fire, fire, 0.5).
efektif(water, fire, 1.5).
efektif(water, rock, 1.5).
efektif(water, electric, 0.5).
efektif(water, water, 0.5).
efektif(electric, water, 1.5).
efektif(electric, flying, 1.5).
efektif(electric, electric, 0.5).
efektif(electric, rock, 0.5).
efektif(flying, electric, 0.5).
efektif(flying, rock, 0.5).
efektif(flying, ice, 0.5).
efektif(rock, fire, 1.5).
efektif(rock, flying, 1.5).
efektif(rock, ice, 1.5).
efektif(rock, water, 0.5).
efektif(rock, rock, 0.5).
efektif(ice, flying, 1.5).
efektif(ice, fire, 0.5).
efektif(ice, rock, 0.5).
efektif(ice, water, 0.5).
efektif(ice, ice, 0.5).
efektif(normal, rock, 0.5).

startbattle:-
    party(1, [Name1, HP1,_,_,Level1], IdxTas1), pokemon(Name1,_,_,_,HPBase1,_,_,_,_,_,_), HPMax1 is HPBase1 + (2 * Level1) - 2
    party(2, [Name2, HP2,_,_,Level2], IdxTas2), pokemon(Name2,_,_,_,HPBase2,_,_,_,_,_,_), HPMax2 is HPBase2 + (2 * Level2) - 2
    party(3, [Name3, HP3,_,_,Level3], IdxTas3), pokemon(Name3,_,_,_,HPBase3,_,_,_,_,_,_), HPMax3 is HPBase3 + (2 * Level3) - 2
    party(4, [Name4, HP4,_,_,Level4], IdxTas4), pokemon(Name4,_,_,_,HPBase4,_,_,_,_,_,_), HPMax4 is HPBase4 + (2 * Level4) - 2
    assertz(maxHP(1, HPMax1)),
    assertz(maxHP(2, HPMax2)),
    assertz(maxHP(3, HPMax3)),
    assertz(maxHP(4, HPMax4)),
    choosePokemon(Return),
    enemyPokemon(NameY,HPY,_,_,_),
    assertz(maxEnemyHP(HPY)),
    write('SENTOKASIHIIIIIIII!!!!!!!!!'), nl, nl,
    write('Your Pokemon : '), write(NameX), nl,
    write('Enemy : '), write(NameY), nl,

    % set everything to 0
    assertz(defStatus(0)),
    assertz(stunChance(0)).

endbattle :- 
    activePokemon(NameX,HPX,_,_,_),
    enemyPokemon(NameY,HPY,_,_,_),
    ( HPX =< 0, HPY =< 0 -> write('Draw!'), draw
    ; HPX =< 0 -> write(NameY), write(' won the match!'), lose
    ; HPY =< 0 -> write(NameX), write(' won the match!'), win
    ), nl,
    retractall(dot(_,_)),
    retractall(defStatus(_)),
    retractall(stunChance(_)).

win:-
    showmap,
    catch-win.

lose:-
    showmap.

draw:-
    showmap.

lifeCheck(Player, Continue):-
    activePokemon(NameX,HPX,_,_,_),
    enemyPokemon(NameY,HPY,_,_,_),
    (   
        HPX > 0, HPY > 0, Player == 1 ->
            Continue = 1,
            nl, write('(Opponent\'s turn.)'), nl
        ;
        HPX > 0, HPY > 0, Player == 0 ->
            Continue = 1,
            nl, write('(Player\'s turn.)'), nl
        ;
        HPX =< 0, HPY > 0 ->
            write(NameX), write(' is down!'), nl,
            choosePokemon(Continue),
            (
                Continue == 1 -> write('(Player\'s turn.)'), nl
                ; true
            )
        ;
        HPY =< 0 ->
            Continue = 0,
            write(NameY), write(' is down!'), nl,
            endbattle
        ; true
    ).

choosePokemon(Continue):-
    party(1, [Name1, HP1,_,_,Level1], IdxTas1), pokemon(Name1,_,_,_,HPBase1,_,_,_,_,_,_),
    party(2, [Name2, HP2,_,_,Level2], IdxTas2), pokemon(Name2,_,_,_,HPBase2,_,_,_,_,_,_),
    party(3, [Name3, HP3,_,_,Level3], IdxTas3), pokemon(Name3,_,_,_,HPBase3,_,_,_,_,_,_),
    party(4, [Name4, HP4,_,_,Level4], IdxTas4), pokemon(Name4,_,_,_,HPBase4,_,_,_,_,_,_),
    (
        HP1 =< 0, HP2 =< 0, HP3 =< 0, HP4 =< ->
            write('No other pokemon to switch anymore!'), nl,
            Continue is 0
        ;   
            Continue is 1,
            write('Choose your pokemon: '), nl, nl,
            (Name1 =/= kosong -> write('1. '), write(Name1), write(' [HP = '), write(HP1), write(']'); true), nl,
            (Name2 =/= kosong -> write('2. '), write(Name2), write(' [HP = '), write(HP2), write(']'); true), nl,
            (Name3 =/= kosong -> write('3. '), write(Name3), write(' [HP = '), write(HP3), write(']'); true), nl,
            (Name4 =/= kosong -> write('4. '), write(Name4), write(' [HP = '), write(HP4), write(']'); true), nl,
            read(Idx),
            switchParty(Idx, Success),
            (
                Success == 0 ->
                    party(Idx, [Name,HP,Atk,Def,Level], IdxTas),
                    retract(activeIndex(_)),
                    assertz(activeIndex(Idx)),
                    retract(activePokemon(_, _, _, _, _)),
                    assertz(activePokemon(Name, HP, Atk, Def, Level)),
                    write('Choosing pokemon '), write(Name), write('!'), nl, nl
                ;
                    party(Idx, [Name,_,_,_,_], IdxTas),
                    write('Fail! '), write(Name), write('is down!'), nl, nl,
                    choosePokemon(Return)
            )
    ).

damage(SPow, AtkX, DefY, ModifierTipe, Return):-
    % Damage = (PowerSkil * ATKPenyerang / DEFBertahan * 1/5 ) * ModifierTipe
    Return is SPow * ModifierTipe * AtkX / (DefY * 5).

normalizeDef(Def, NormalDef):-    
    defStatus(DefMov),
    (
        DefMov == 1 ->
            NormalDef is Def * 10 / 13,
            retract(defStatus(_)),
            assertz(defStatus(0))
        ; 
            NormalDef is Def
    ).

calculateDOT(Player, Name, HP, NewHP):-
    (
        dot(Player, 3, 1), dot(Player3, 2) -> 
            Mul3 = 2,
            retract(dot(Player, 3, 2)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl,
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ;
        dot(Player, 3, 1) ->
            Mul3 = 1,
            retract(dot(Player, 3, 1)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ;
        dot(Player, 3, 2) ->
            Mul3 = 1,
            retract(dot(Player, 3, 2)),
            assertz(dot(Player, 3, 1)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ; Mul3 = 0
    ), 
    (
        dot(Player, 5, 1), dot(Player5, 2) -> 
            Mul5 = 2,
            retract(dot(Player, 5, 2)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl,
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ;
        dot(Player, 5, 1) ->
            Mul5 = 1,
            retract(dot(Player, 5, 1)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ;
        dot(Player, 5, 2) ->
            Mul5 = 1,
            retract(dot(Player, 5, 2)),
            assertz(dot(Player, 5, 1)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ; Mul5 = 0
    ), 
    NewHP = HP - (3*Mul3) - (5*Mul5).

nameTypeEff(NameX, NameY, Return):-
    pokemon(NameX,_,TipeX,_,_,_,_,_,_,_,_),
    pokemon(NameY,_,TipeY,_,_,_,_,_,_,_,_),
    (
        efektif(TipeX, TipeY, ModifierTipe) ->
            Return is ModifierTipe
        ;
            Return = 1
    ). % !!!! THIS MIGHT BE WRONG !!!!

attack:-
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance == 1 -> poke_attack(1)
                ; true
            )
        ; poke_attack(1)
    ),
    lifeCheck(1, Continue),
    (
        Continue == 1 -> 
            random(1, 3, Act),
            enemyturn(Act)
        ; endbattle
    ).

defend:-
    poke_defend(1),
    lifeCheck(1, Continue),
    (
        Continue == 1 -> 
            random(1, 3, Act),
            enemyturn(Act)
        ; endbattle
    ).

skill(Num):-
    activePokemon(NameX,_,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    (
        Num == 1 ->
            poke_skill(1, S1), % 1 == skill dari player ke musuh
            lifeCheck(1, Continue),
            (
                Continue == 1 -> 
                    random(1, 3, Act),
                    enemyturn(Act)
                ; endbattle
            )
        ; LevelX > 9, Num == 2 ->
            poke_skill(1, S2),
            lifeCheck(1, Continue),
            (
                Continue == 1 -> 
                    random(1, 3, Act),
                    enemyturn(Act)
                ; endbattle
            )
        ; write('Skill is invalid! What are you trying to access :p')
    ).

skillcheck:-
    activePokemon(NameX,_,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    write('1. '), write(S1), nl,
    (
        LevelX > 9 ->
            write('2. '), write(S2), nl
        ; true
    ).

enemyturn(1):-
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance == 1 -> poke_attack(0)
                ; true
            )
        ; poke_attack(0)
    ),
    lifeCheck(0, Continue).

enemyturn(2):-
    poke_defend(0),
    lifeCheck(0, Continue).

enemyturn(3):-
    enemyPokemon(_,_,_,_,LevelX),
    (
        LevelX > 9 ->
            random(1, 3, Snum),
            poke_skill(0, Snum)
        ; poke_skill(0, 1)
    ),
    lifeCheck(0, Continue).

% PROSES ATTACK
% PLAYER = 1 JIKA PENYERANG ADALAH PEMAIN
% PLAYER = 0 JIKA PENYERANG ADALAH LAWAN
poke_attack(Player):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
            enemyPokemon(NameY, HPY, AtkY, DefY, LevelY),
            maxEnemyHP(MaxHPY)
        ; 
            activePokemon(NameY, HPY, AtkY, DefY, LevelY),
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX),
            activeIndex(Idx),
            maxHP(Idx,MaxHPY)
    ),

    % Pikachu menyerang Bulbasaur!
    write(NameX), write(' menyerang '), write(NameY), write('!'), nl,
    
    nameTypeEff(NameX, NameY, ModifierTipe), % efektivitas tipe
    damage(1, AtkX, DefY, ModifierTipe, Dmg),
    NewHPY is HPY - Dmg,
    write('HP '), write(NameY), write(' tersisa '), write(NewHPY), write('/'), write(MaxHPY), nl,

    calculateDOT(Player, NameX, HPX, NewHPX),
    normalizeDef(DefY, NormalDefY),
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,NewHPX,AtkX,DefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,NewHPY,AtkY,NormalDefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,NewHPX,AtkX,DefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,NewHPY,AtkY,NormalDefY,LevelY))
    ).

poke_defend(Player):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
            enemyPokemon(NameY, HPY, AtkY, DefY, LevelY)
        ; 
            activePokemon(NameY, HPY, AtkY, DefY, LevelY),
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX)
    ),
    write(NameX), write(' dalam posisi bertahan! Defense naik 30% untuk 1 turn.'), nl,
    calculateDOT(Player, NameX, HPX, NewHPX),
    normalizeDef(DefY, NormalDefY),

    retract(defStatus(_)),
    assertz(defStatus(1)),
    NewDefX is DefX * 13 / 10,
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,NewHPX,AtkX,NewDefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,HPY,AtkY,NormalDefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,NewHPX,AtkX,NewDefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,HPY,AtkY,NormalDefY,LevelY))
    ).

% DAFTAR SKILL
poke_skill(Player, SName):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
            enemyPokemon(NameY, HPY, AtkY, DefY, LevelY),
            NotPlayer = 0,
            maxEnemyHP(MaxHPY)
        ; 
            activePokemon(NameY, HPY, AtkY, DefY, LevelY),
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX),
            NotPlayer = 1,
            activeIndex(Idx),
            maxHP(Idx,MaxHPY)
    ),

    skillPokemon(SName, SType, SPow, SEff),
    write(NameX), write(' menggunakan skill '), write(SName), write('!!'), nl,
    pokemon(NameY,_,TipeY,_,_,_,_,_,_,_,_),
    (
        efektif(SType, TipeY, ModifierTipe) ->
            damage(SPow, AtkX, DefY, ModifierTipe, Dmg)
        ;
            ModifierTipe = 1,
            damage(SPow, AtkX, DefY, ModifierTipe, Dmg)
    ), % !!!! THIS MIGHT BE WRONG !!!!
    NewHPY is HPY - Dmg,
    write('HP '), write(NameY), write(' tersisa '), write(NewHPY), write('/'), write(MaxHPY), nl,

    normalizeDef(DefY, NormalDefY),
    (
        % Checking for Effects
        SEff == burn ->
            assertz(dot(Player, 3, 2))
        ;
        SEff == burn2 ->
            assertz(dot(Player, 5, 2))
        ;
        SEff == atk_down ->
            NewAtkY is AtkY - 3
        ;
        SEff == paralyze ->
            retract(stunChance(0)),
            assertz(stunChance(1))
        ;
        SEff == heal_sleep ->
            NewHPX is HPX * 140 / 100
        ; NewAtkY is AtkY, NewHPX is HPX
    ),
    calculateDOT(Player, NameX, NewHPX, NewHPX2),
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,NewHPX2,AtkX,DefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,NewHPY,NewAtkY,NormalDefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,NewHPX2,AtkX,DefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,NewHPY,NewAtkY,NormalDefY,LevelY))
    ).
    