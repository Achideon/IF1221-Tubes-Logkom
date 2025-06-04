clear :-
    put(27), write('[2J'),  
    put(27), write('[H'),    
    flush_output.


typing_effect([]).
typing_effect([H|T]) :-
    put_code(H),            
    flush_output,           
    sleep(0.09),              
    typing_effect(T).

type_string(Atom) :-
    atom_codes(Atom, Codes),
    typing_effect(Codes), nl.

loading :- 
    write('Loading'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), nl,
    write('Please Wait for a moment'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,
    sleep(1), write('.'), flush_output,nl.

clear :-
    put(27), write('[2J'),  
    put(27), write('[H'),    
    flush_output.

show_logo_lines([]).
show_logo_lines([H|T]) :-
    write(H), nl,
    sleep(0.1),
    show_logo_lines(T).





