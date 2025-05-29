:- include('map.pl').
:- include('ascii.pl').

typing_effect([]).
typing_effect([H|T]) :-
    put_code(H),            
    flush_output,           
    sleep(0.1),              
    typing_effect(T).

type_string(Atom) :-
    atom_codes(Atom, Codes),
    typing_effect(Codes), nl.

mewtwob :- 
    clear, 
    type_string('Hey...'),
    type_string('WHATS GOING ON?????'),
    type_string('AAAAAAAAAAAAAAAAAAAAAAAAAAA'),
    clear,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    clear,
    type_string('Where...'), sleep(1),
    type_string('am I ?...'), sleep(1),
    clear,
    type_string('ROAAAAAARRR'), sleep(1),
    clear,
    type_string('Unknown Pokemon appeared!'),
    ascii_mewtwo.




clear :-
    put(27), write('[2J'),  
    put(27), write('[H'),    
    flush_output.
