:- include('facts.pl').
:- include('inventory.pl').
:- include('map.pl').

:- dynamic(effect/2).
:- dynamic(defStatus/2).

:- dynamic(party/3).
:- dynamic(activePokemon/5).
:- dynamic(activeIndex/1).
:- dynamic(enemyPokemon/5).
:- dynamic(maxEnemyHP/1).
:- dynamic(maxHP/2).
:- dynamic(dot/3).
:- dynamic(stunChance/1).
:- dynamic(confuseChance/1).
:- dynamic(temp_enemy_name/1).
% activePokemon(Name, HP, ATK, DEF, Level)
% enemyPokemon(Name, HP, ATK, DEF, Level)
hitungMaxHP(Counts):-
    \+party(Counts, [Name, HP,_,_,Level], IdxTas),!.
hitungMaxHP(Counts):-
    party(Counts, [Name, HP,_,_,Level], IdxTas), pokemon(Name,_,_,_,HPBase,_,_,_,_,_,_), HPMax is HPBase + (2 * Level) - 2,
    assertz(maxHP(Counts, HPMax)),
    Counts1 is Counts + 1,
    hitungMaxHP(Counts1),!.

startbattle:-
    % assertz(party(1, [charmander, 59,27,22,13], 1)), % PLACEHOLDER
    % assertz(party(2, [wartortle, 70,27,30,16], 2)), % PLACEHOLDER
    % assertz(party(3, [pikachu, 52,27,21,12], 3)), % PLACEHOLDER
    % assertz(party(4, [snorlax, 90,40,30,11], 4)), % PLACEHOLDER
    hitungMaxHP(1),
    %assertz(activeIndex(0)),
    % assertz(enemyPokemon(articuno,88,42,49,15)), % PLACEHOLDER
    enemyPokemon(NameY,HPY,_,_,_),
    assertz(maxEnemyHP(HPY)), 
    sleep(2),clear,  nl,nl, nl, ascii_start_battle, sleep(2),clear, nl, nl,
    printStatus,

    % set everything to 0
    assertz(defStatus(0, 0)),
    assertz(defStatus(0, 1)),
    assertz(stunChance(0)),
    assertz(confuseChance(0)),
    playerTurn.

endbattle :- 
    activePokemon(NameX,HPX,_,_,_),
    enemyPokemon(NameY,HPY,_,_,_),
    calculateDOTandDEF(0),
    calculateDOTandDEF(1),
    retractall(temp_enemy_name(_)),
    assertz(temp_enemy_name(NameY)),
    retractall(activePokemon(_,_,_,_,_)),
    retractall(enemyPokemon(_,_,_,_,_)),
    (
        dot(_,_,_) -> retractall(dot(_,_,_))
        ; true
    ),
    retractall(defStatus(_,_)),
    retractall(stunChance(_)),
    retractall(confuseChance(_)),
    retractall(maxEnemyHP(_)),
    retractall(maxHP(_,_)),
    retractall(activeIndex(_)),
    retractall(encountered(_)),
    assertz(encountered(false)),
    retractall(battleStatus(_)),
    assertz(battleStatus(0)),
    ( HPX =< 0, HPY =< 0 -> write('Draw!'),sleep(3), nl, draw
    ; HPX =< 0 -> write(NameY), write(' won the match!'), nl, write('YOU LOSE!'),sleep(3), nl, lose
    ; HPY =< 0 -> write(NameX), write(' won the match!'), nl, write('YOU WIN!'), nl,sleep(3), win
    ; write('System error! HP left is'), write(HPX), write(' '), write(HPY), nl
    ).

win :-
    temp_enemy_name(NameY),
    bossbattle(Last),
    (
        NameY == mewtwo ->
            retractall(endbattle_done(_)),
            assertz(endbattle_done(true)),
            write('YOU DEFEATED MEWTWO!'), nl,
            end_game
        ;
        Last == 1 -> end_game
        ;
        updateAfterBattle(1, 1),
        catch_win,
        itemDrop
    ).

lose :-
    temp_enemy_name(NameY),
    (
        NameY == mewtwo ->
            type_string('You were defeated by MEWTWO...'),
            type_string('Do you want to retry the battle? (yes/no)'),
            write('> '), read(Resp),
            (
                Resp == yes ->
                    clear,
                    type_string('Ha Ha Ha'),
                    type_string('Do you really think We\'ll restart it for you??'),
                    type_string('TOO BAD, BYE BYE'),
                    clear, halt.
                ; 
                Resp == no ->
                    clear,
                    type_string('Exiting Game. . .'),sleep(2), halt
            )
        ;
        updateAfterBattle(0, 1),
        showmap
    ).

draw:-
    updateAfterBattle(0,1),
    showmap.

playerTurn:-
    write('=========== MAKE YOUR MOVE! ============'), nl,
    write(' >> attack.'), nl, write(' >> defend.'), nl,
    write(' >> skill.'), nl,write(' >> item.'), nl, nl,
    write('Your move: '), read(Input), sleep(1),
    moveValidity(Input, CorrectedInput), clear,
    sleep(0.5), write('.'), flush_output,
    sleep(0.5), write('.'), flush_output,
    sleep(0.5), write('.'), flush_output,
    sleep(0.5), write('.'), nl, clear, nl,
    stunCheck(IsStunned),
    (
        IsStunned == 1 -> type_string('Pokemon is paralyzed! Unable to attack'), nl
        ; call(CorrectedInput)
    ),
    calculateDOTandDEF(1),
    sleep(0.5),
    printStatus,
    updateParty,
    lifeCheck(1, Continue),
    (
        Continue == 1 -> 
            type_string('Enemy pokemon is thinking'), 
                sleep(1), write('.'), flush_output,
                sleep(1), write('.'), flush_output,
                sleep(1), write('.'), flush_output,
                sleep(1), write('.'), nl, clear, nl,
            enemyTurn
        ; endbattle
    ).

enemyTurn:-
    random(1, 4, Act),
    sleep(1),
    stunCheck(IsStunned),
    (
        IsStunned == 1 -> type_string('Enemy pokemon is paralyzed! Unable to attack'), nl
        ; 
        Act == 1 -> type_string('Enemy chooses to attack!'), poke_attack(0)
        ;
        Act == 2 -> type_string('Enemy chooses to defend!'), poke_defend(0)
        ;
        Act == 3 -> type_string('Enemy chooses to use their skill!'), enemy_choose_skill
    ),
    calculateDOTandDEF(0),
    sleep(2),
    printStatus,
    updateParty,
    lifeCheck(0, Continue),
    (
        Continue == 1 -> 
            (
                confuseChance(1) ->
                retract(confuseChance(1)),
                assertz(confuseChance(0)),
                random(1, 6, Chance),
                (
                    Chance > 1 -> playerTurn
                    ; type_string('Player is confused! Turn skipped!'),nl,nl, enemyTurn
                )
            ; playerTurn
            )
        ; endbattle
    ).

moveValidity(Input, NewInput):-
    (
        Input \== attack, Input \== defend, Input \== skill,Input \== item ->
            type_string('This move doesn\'t exist! Please pick another move'), nl,
            write('Your move: '), read(AnotherInput),
            moveValidity(AnotherInput, NewInput)
        ; NewInput = Input
    ).

stunCheck(Return):-
    (
        stunChance(1) ->
            retract(stunChance(1)),
            assertz(stunChance(0)),
            random(1, 6, Chance),
            (
                Chance > 1 -> Return is 0
                ; Return is 1
            )
        ; 
        Return is 0
    ).

lifeCheck(Player, Continue):-
    activePokemon(NameX,HPX,_,_,_),
    enemyPokemon(NameY,HPY,_,_,_),      
    midtriggered(Mid),
    (
        NameY == mewtwo, HPY =< 100, Mid = 0 -> mid_fight
        ; true
    ),
    (   
        HPX > 0, HPY > 0, Player == 1 ->
            Continue is 1,
            nl, type_string('(Opponent\'s turn.)')
        ;
        HPX > 0, HPY > 0, Player == 0 ->
            Continue is 1,
            nl, type_string('(Player\'s turn.)')
        ;
        HPX =< 0, HPY > 0 ->
            write(NameX), type_string(' is down!'), nl,
            retractall(stunChance(_)),
            assertz(stunChance(0)),
            retractall(confuseChance(_)),
            assertz(confuseChance(0)),
            (
                dot(_,_,_) -> retractall(dot(_,_,_))
                ; true
            ),
            resetStat,
            chooseActive(Continue),
            (
                Continue == 1 -> type_string('(Player\'s turn.)')
                ; true
            )
        ;
        HPY =< 0 ->
            Continue is 0,
            write(NameY), type_string(' is down!'), nl
        ; true
    ).

updateParty:-
    activeIndex(Idx),
    activePokemon(NameX, HPX, AtkX, DefX, LevelX),
    party(Idx,_,IdxTas),
    retract(party(Idx,_,_)),
    assertz(party(Idx,[NameX, HPX, AtkX, DefX, LevelX],IdxTas)).

resetStat:-
    activeIndex(Idx),
    retract(activePokemon(NameX, HPX, AtkX, DefX, LevelX)),
    assertz(activePokemon(NameX, 0, AtkX, DefX, LevelX)),
    pokemon(NameX,_,_,BaseLvl,_,BaseAtk,BaseDef,_,_,_,_),
    party(Idx,_,IdxTas),
    AtkX2 is LevelX - BaseLvl + BaseAtk,
    DefX2 is LevelX - BaseLvl + BaseDef,
    retract(party(Idx,_,_)),
    assertz(party(Idx,[NameX, 0, AtkX2, DefX2, LevelX],IdxTas)).

hitAoE(Dmg, Count):-
    \+party(Count,[_, _, _, _, _],_),!.

hitAoE(Dmg, Count):-
    activeIndex(Idx),
    (
        Count \== Idx ->
            retract(party(Count,[NameX, HPX, AtkX, DefX, LevelX],IdxTas)),
            NewHPX is HPX - Dmg,
            assertz(party(Count,[NameX, NewHPX, AtkX, DefX, LevelX],IdxTas))
        ; true
    ),
    NextPokemon is Count + 1,
    hitAoE(Dmg, NextPokemon).

damage(SPow, AtkX, DefY, ModifierTipe, Return):-
    % Damage = (PowerSkil * ATKPenyerang / DEFBertahan * 1/5 ) * ModifierTipe
    Return is SPow * ModifierTipe * AtkX / DefY * 5.

calculateDOTandDEF(Player):-
    (
        Player == 1 ->
            activePokemon(Name,HP,Atk,Def,Level),
            enemyPokemon(NameY,HPY,AtkY,DefY,LevelY),
            NotPlayer is 0
        ; 
            enemyPokemon(Name,HP,Atk,Def,Level),
            activePokemon(NameY,HPY,AtkY,DefY,LevelY),
            NotPlayer is 1
    ),
    (
        dot(Player, 3, 1), dot(Player, 3, 2) -> 
            Mul3 is 2,
            retract(dot(Player, 3, 2)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl,
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ;
        dot(Player, 3, 1) ->
            Mul3 is 1,
            retract(dot(Player, 3, 1)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ;
        dot(Player, 3, 2) ->
            Mul3 is 1,
            retract(dot(Player, 3, 2)),
            assertz(dot(Player, 3, 1)),
            write(Name), write(' terkena efek burn!'), write(' -3HP'), nl
        ; Mul3 is 0
    ), 
    (
        dot(Player, 5, 1), dot(Player, 5, 2) -> 
            Mul5 is 2,
            retract(dot(Player, 5, 2)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl,
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ;
        dot(Player, 5, 1) ->
            Mul5 is 1,
            retract(dot(Player, 5, 1)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ;
        dot(Player, 5, 2) ->
            Mul5 is 1,
            retract(dot(Player, 5, 2)),
            assertz(dot(Player, 5, 1)),
            write(Name), write(' terkena efek burn!'), write(' -5HP'), nl
        ; Mul5 is 0
    ), 
    NewHP is HP - (3*Mul3) - (5*Mul5),

    defStatus(DefMov, NotPlayer),
    (
        DefMov == 1 ->
            NormalDefY is DefY * 10 / 13,
            retract(defStatus(1,NotPlayer)),
            assertz(defStatus(0,NotPlayer))
        ; 
            NormalDefY is DefY
    ),
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(Name,NewHP,Atk,Def,Level)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,HPY,AtkY,NormalDefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(Name,NewHP,Atk,Def,Level)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,HPY,AtkY,NormalDefY,LevelY))
    ).

nameTypeEff(NameX, NameY, Return):-
    pokemon(NameX,_,TipeX,_,_,_,_,_,_,_,_),
    pokemon(NameY,_,TipeY,_,_,_,_,_,_,_,_),
    (
        efektif(TipeX, TipeY, ModifierTipe) ->
            Return is ModifierTipe
        ;
            Return = 1
    ). % !!!! THIS MIGHT BE WRONG !!!!

print_battle_ui(NameX, HPX, AtkX, DefX, NameY, HPY, AtkY, DefY) :-
    write('========================================'),nl,
    write(' >> You send out your Pokemon: '), write(NameX),nl,
    write('   - HP  : '), write(HPX),nl,
    write('   - ATK : '), write(AtkX), nl,
    write('   - DEF : '), write(DefX), nl, nl,
    write(' >> An enemy '), write(NameY),write(' appears!'),nl,
    write('   - HP  : '), write(HPY), nl,
    write('   - ATK : '), write(AtkY),nl,
    write('   - DEF : '), write(DefY),nl,
    write('========================================'),nl,nl.


printStatus:-
    clear,
    activePokemon(NameX, HPX, AtkX, DefX, LevelX),
    enemyPokemon(NameY, HPY, AtkY, DefY, LevelY),
    ascii_pokemon(NameY), nl, nl,
    print_battle_ui(NameX, HPX, AtkX, DefX, NameY, HPY, AtkY, DefY).
   
attack:-
    poke_attack(1).

defend:-
    poke_defend(1).

skill:-
    nl, type_string('Choose Skill!'),
    skillList,
    write('Your skill: '),
    read(Num),
    choose_skill(Num).

choose_skill(Num):-
    activePokemon(NameX,_,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    (
        Num == 1 ->
            poke_skill(1, S1) % 1 == skill dari player ke musuh
        ; LevelX > 4, Num == 2 ->
            poke_skill(1, S2)
        ; write('Skill is invalid! What are you trying to access :p'), nl, nl, skill
    ).

skillList:-
    activePokemon(NameX,_,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    write('1. '), write(S1), nl,
    (
        LevelX > 4 ->
            write('2. '), write(S2), nl
        ; true
    ).


enemy_choose_skill:-
    enemyPokemon(NameX,HPX,_,_,LevelX),
    pokemon(NameX,_,_,_,_,_,_,_,_,S1,S2),
    (
        NameX == mewtwo, HPX > 100 -> poke_skill(0, S1)
        ;
        NameX == mewtwo, HPX =< 100 -> poke_skill(0, S2)
        ;
        LevelX > 4 ->
            random(1, 3, Snum),
            (
                Snum == 1 -> poke_skill(0, S1) ; poke_skill(0, S2)
            )
        ; poke_skill(0, S1)
    ).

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
    nl, write(NameX), write(' menyerang '), write(NameY), write('!'),sleep(2), nl,
    
    nameTypeEff(NameX, NameY, ModifierTipe), % efektivitas tipe
    damage(1, AtkX, DefY, ModifierTipe, Dmg),
    NewHPY is HPY - Dmg,
    write('HP '), write(NameY), write(' tersisa '), write(NewHPY), write('/'), write(MaxHPY),sleep(2), nl, nl,
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,HPX,AtkX,DefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,NewHPY,AtkY,DefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,HPX,AtkX,DefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,NewHPY,AtkY,DefY,LevelY))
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
    nl, write(NameX), write(' dalam posisi bertahan! Defense naik 30% untuk 1 turn.'),sleep(1), nl, nl,
    retract(defStatus(0,Player)),
    assertz(defStatus(1,Player)),
    NewDefX is DefX * 13 / 10,
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,HPX,AtkX,NewDefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,HPY,AtkY,DefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,HPX,AtkX,NewDefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,HPY,AtkY,DefY,LevelY))
    ).

% DAFTAR SKILL
poke_skill(Player, SName):-
    (
        Player == 1 ->
            activePokemon(NameX, HPX, AtkX, DefX, LevelX),
            enemyPokemon(NameY, HPY, AtkY, DefY, LevelY),
            NotPlayer = 0,
            activeIndex(Idx),
            maxHP(Idx,MaxHPX),
            maxEnemyHP(MaxHPY)
        ; 
            activePokemon(NameY, HPY, AtkY, DefY, LevelY),
            enemyPokemon(NameX, HPX, AtkX, DefX, LevelX),
            NotPlayer = 1,
            activeIndex(Idx),
            maxHP(Idx,MaxHPY),
            maxEnemyHP(MaxHPX)
    ),

    skillPokemon(SName, SType, SPow, SEff),
    nl, write(NameX), write(' menggunakan skill '), write(SName), write('!!'),sleep(1), nl,
    pokemon(NameY,_,TipeY,_,_,_,_,_,_,_,_),
    (
        efektif(SType, TipeY, ModifierTipe) ->
            damage(SPow, AtkX, DefY, ModifierTipe, Dmg)
        ;
            ModifierTipe = 1,
            damage(SPow, AtkX, DefY, ModifierTipe, Dmg)
    ), % !!!! THIS MIGHT BE WRONG !!!!
    NewHPY is HPY - Dmg,
    write('HP '), write(NameY), write(' tersisa '), write(NewHPY), write('/'), write(MaxHPY), sleep(2), nl, nl,
    (
        % Checking for Effects
        NameY = mewtwo, SEff \= none ->
            NewAtkY is AtkY, 
            NewHPX is HPX, 
            type_string('HAHAHAHAHAHA, YOUR CHEAP EFFECTS ARE NO MATCH')
        ;
        SEff == burn ->
            assertz(dot(NotPlayer, 3, 2)),
            NewAtkY is AtkY, NewHPX is HPX
        ;
        SEff == burn2 ->
            assertz(dot(NotPlayer, 5, 2)),
            NewAtkY is AtkY, NewHPX is HPX
        ;
        SEff == atk_down ->
            (
                AtkY < 3 -> NewAtkY is AtkY
                ; NewAtkY is AtkY - 3
            ),
            NewHPX is HPX
        ;
        SEff == paralyze ->
            retract(stunChance(0)),
            assertz(stunChance(1)),
            NewAtkY is AtkY, NewHPX is HPX
        ;
        SEff == confuse ->
            retract(confuseChance(0)),
            assertz(confuseChance(1)),
            NewAtkY is AtkY, NewHPX is HPX
        ;
        SEff == aoe ->
            hitAoE(Dmg, 1),
            NewAtkY is AtkY, NewHPX is HPX
        ;
        SEff == heal_sleep ->
            NewAtkY is AtkY,
            NewHPX is HPX + 40 / 100 * MaxHPX
        ; NewAtkY is AtkY, NewHPX is HPX
    ),
    (
        Player == 1 ->
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameX,NewHPX,AtkX,DefX,LevelX)),
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameY,NewHPY,NewAtkY,DefY,LevelY))
        ; 
            retract(enemyPokemon(_,_,_,_,_)),
            assertz(enemyPokemon(NameX,NewHPX,AtkX,DefX,LevelX)),
            retract(activePokemon(_,_,_,_,_)),
            assertz(activePokemon(NameY,NewHPY,NewAtkY,DefY,LevelY))
    ).
    

