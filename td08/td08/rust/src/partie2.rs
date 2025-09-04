// === Exercice 6 ===

pub fn affiche() {
    let mut x = 1;
    let mut f1 = move || {
        x += 1;
        x
    };
    let mut f2 = || {
        x += 4;
        x
    };
    println!("{} {}", f1(), f2());
}

// === Exercice 7 ===
/*
On ne peut pas implémenter Copy pour n'importe quelle fermeture, parce qu'on peut avoir des variables non-Copy
dans l'environnement de la fermeture. Par contre, le cas où on peut le faire est quand toutes les variables
de l'environnement sont Copy.
*/
// === Exercice 8 ===

#[test]
fn increment() {
    let iter = (0..10).map(|x| x + 1);

    assert!(Iterator::eq(iter, 1..11));
}

// === Exercice 9 ===

fn count_with_map<I: Iterator>(i: I) -> usize {
    let mut num = 0;
    let _ = i.map(|_| num += 1).collect::<Vec<_>>();
    num
}

#[test]
fn count_iterator() {
    assert_eq!(count_with_map(0..10), 10);
    assert_eq!(count_with_map((0..10).filter(|x| x % 2 == 0)), 5);
    assert_eq!(count_with_map(vec![1, 2, 3, 10].into_iter()), 4);
}

// === Exercice 10 ===
/*
Non, car Fn prend des emprunts immutables des variables de la signature et FnMut, prend des mutable des variables
de l'environemetn, et tout ce qu'on peut faire avec une référence imutable on peut le faire avec une référence
mutable (de la meme variable).
*/
pub fn call_fn_once<F: FnOnce()>(f: F) {
    f()
}
pub fn call_fn_mut<F: FnMut()>(mut f: F) {
    f()
}
pub fn call_fn<F: Fn()>(f: F) {
    f()
}

// === Exercice 11 ===
/*
1. FnOnce
2. FnMut
3. FnMut
4. FnMut
*/
