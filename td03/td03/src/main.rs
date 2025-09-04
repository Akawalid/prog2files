//==== Exercice 10 ====
/*
    fn main() {
        println!("Taille de u8 : {} octets", std::mem::size_of::<u8>());
        println!("Taille de u32 : {} octets", std::mem::size_of::<u32>());
        println!("Taille de u64 : {} octets", std::mem::size_of::<u64>());
        println!("Taille de usize : {} octets", std::mem::size_of::<usize>());
    }

    u8   : 1 octet
    u32  : 4 octets
    u64  : 8 octets
    usize: ça dépend de l'architecture, dans mon cas: 8 octets
*/

//===== Exercice 11 =====
/*
la taille de b est 8 octets.
la taiile de *b est 4 octets.

la mémoire totale occupé par l'objet est 12 octets.
*/

//==== Exercice 12 =====
/*
la taille de v est 24 octets.
la taille de v[0] est 4 octets.
La taille totale occupée est 5 * 4 + 24  = 44 octets
*/

fn main() {
    println!("Taille de u8 : {} octets", std::mem::size_of::<u8>());
    println!("Taille de u32 : {} octets", std::mem::size_of::<u32>());
    println!("Taille de u64 : {} octets", std::mem::size_of::<u64>());
    println!("Taille de usize : {} octets", std::mem::size_of::<usize>());

    let b = Box::new(42);
    println!("Taille de b : {} octets", std::mem::size_of_val(&b));
    println!("Taille de *b : {} octets", std::mem::size_of_val(&*b));

    let v = vec![1, 2, 3, 4, 5];
    println!("Taille de v : {} octets", std::mem::size_of_val(&v));
    println!("Taille de v[0] : {} octets", std::mem::size_of_val(&v[0]));
}
