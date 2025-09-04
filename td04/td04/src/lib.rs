#![allow(dead_code, unused_imports)]

// Décommenter les tests au fur et à mesure !

// ================================================
// =================== Partie 1 ===================
// ================================================

// ===== Exercice 1 =====

/*
la fonction ne compile pas parceque le type générique T n'implément pas le trait std::fmt::Debug, ou
std::fmt::Display.
*/

fn my_print<T: std::fmt::Display>(x: T) {
    println!("x vaut {}", x);
}

//deuxième solution
// fn my_print<T: std::fmt::Debug>(x: T) {
//     println!("x vaut {:?}", x);
// }

// ===== Exercice 2 =====
struct Color {
    r: u8,
    g: u8,
    b: u8,
}

//On ne peut pas appeler my_print sur le type Color parceque ce dernièr n'implémnet pas le trait Display

use std::fmt;

impl fmt::Display for Color {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "({}, {}, {})", self.r, self.g, self.b)
    }
}
#[test]
fn color_display() {
    let yellow = Color {
        r: 0xff,
        g: 0xff,
        b: 0x00,
    };
    let purple = Color {
        r: 0xff,
        g: 0xff,
        b: 0x00,
    };
    let black = Color {
        r: 0x00,
        g: 0x00,
        b: 0x00,
    };
    my_print(yellow);
    my_print(purple);
    my_print(black);
}

// ===== Exercice 3 =====

struct Display2<T, U>(T, U);

impl<T: fmt::Display, U: fmt::Display> fmt::Display for Display2<T, U> {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "({}, {})", self.0, self.1)
    }
}

// #[test]
// fn display_2() {
//     assert_eq!(format!("{}", Display2(1, 2)), "12");
//     assert_eq!(
//         format!("{}", Display2(Display2("hello", " world !"), 78)),
//         "hello world !78"
//     );
// }

// ================================================
// =================== Partie 2 ===================
// ================================================

// ===== Exercice 4 =====
fn is_evens(it: impl Iterator<Item = u32>) -> bool {
    for e in it {
        if e % 2 == 1 {
            return false;
        }
    }
    return true;
}
#[test]
fn test_is_even() {
    assert_eq!(is_evens([2, 4, 6, 10].into_iter()), true);
    assert_eq!(is_evens(1..5), false);
}

// ===== Exercice 5 =====
struct Circle {
    max: u32,
    cur: u32,
}

impl Circle {
    fn new(n: u32) -> Self {
        Self { max: n, cur: 0 }
    }
}

// Implémenter `Iterator` pour `Circle`
impl Iterator for Circle {
    type Item = u32;
    fn next(&mut self) -> Option<Self::Item> {
        let current = self.cur;
        self.cur = (self.cur + 1) % self.max;
        Some(current)
    }
}

#[test]
fn test_circle() {
    assert_eq!(
        Circle::new(3).take(6).collect::<Vec<_>>(),
        [0, 1, 2, 0, 1, 2]
    );
}

// ===== Exercice 6 =====

//le programm en dessous est faux parce que il utilise litérateur circulaire qu'on a défini en dessus,
//il ne s'arrete pas, par conséquent, ne calcule pas la somme voulu.

// fn somme_entiers(n: u32) -> u32 {
//     let it = Circle::new(n);
//     let mut total = 0;
//     for x in it {
//         total += x;
//     }
//     total
// }

fn somme_entiers(n: u32) -> u32 {
    let it = Circle::new(n);
    let mut total = 0;
    for x in it.take(n as usize) {
        total += x;
    }
    total
}

#[test]
fn somme_n_est_correcte() {
    let n = 20;
    let somme = somme_entiers(n);
    assert_eq!(somme, (n * (n - 1)) / 2);
}

// ===== Exercice 7 =====

fn somme_entiers_pairs(n: u32) -> u32 {
    let it = Circle::new(n);
    let mut total = 0;
    for x in it.take(n as usize).filter(|x| x % 2 == 0) {
        total += x;
    }
    total
}

#[test]
fn somme_pairs() {
    let n = 20;
    let somme = somme_entiers_pairs(n);
    assert_eq!(somme, (n - 1) / 2 * ((n - 1) / 2 + 1));
}

// ===== Exercice 8 =====

fn is_sorted<T: Ord + fmt::Display>(mut it: impl Iterator<Item = T>) -> bool {
    let prev = it.next();
    match prev {
        None => (),
        Some(p) => {
            let mut pr = p;
            for e in it {
                if e < pr {
                    return false;
                }
                pr = e;
            }
        }
    }

    return true;
}

#[test]
fn test_is_sorted() {
    assert_eq!(is_sorted([5u16, 10u16, 3].into_iter()), false);
    assert_eq!(is_sorted(-4..=13), true);
}

//Exercice 9

// Je pense qu'il y a une erreur dans la déclaration du type Bomb : il s'agit plutôt de tick: bool
// et non de tick: false.
// L'itérateur n'est pas valide, car il inverse la sémantique de None et de Some dans l'itération.
// Ainsi, s'il est utilisé dans une boucle for, la boucle n'itère jamais, sauf si tick vaut initialement 0,
// auquel cas elle effectue une seule itération (la boucle for s'arrête lorsque l'itérateur renvoie None).

// ================================================
// =================== Partie 3 ===================
// ================================================

//            +---- type of elements
//            |
//            v  v--- dimensions
#[derive(Debug)]
struct Tensor<E, D>(Vec<E>, D);

#[derive(Debug, PartialEq, Eq, Clone, Copy)]
struct Dim<I>(I);

type Dim0 = Dim<[usize; 0]>;
type Dim1 = Dim<[usize; 1]>;
type Dim2 = Dim<[usize; 2]>;
type Dim3 = Dim<[usize; 3]>;

type Vector<E> = Tensor<E, Dim1>;
type Matrix<E> = Tensor<E, Dim2>;

use std::ops::{Add, Index};

// ===== Exercice 10/11/12 =====

// //Exercice 10
// impl Add<&Vector<u64>> for &Vector<u64> {
//     type Output = Vector<u64>;

//     fn add(self, rhs: &Vector<u64>) -> Self::Output {
//         //assert that the dimensions are coherent with the vector: vec.length = Product(d_i) / d_i \in Dimension
//         if self.1 != rhs.1 {
//             panic!("The provided vectors are not of the same length")
//         }

//         let result_data: Vec<u64> = self
//             .0
//             .iter()
//             //permet de fusionner les deux itérateurs rhs et lhs
//             .zip(rhs.0.iter())
//             //on récupére un emprunt des élements
//             .map(|(&a, &b)| a + b)
//             //collect permet de convertir vers un vec
//             .collect();

//         return Tensor(result_data, self.1);
//     }
// }

// #[test]
// fn tensor_add() {
//     let v: Vector<u64> = Tensor(vec![1, 2, 3, 4, 5, 6, 7, 8, 9], Dim([9]));
//     let w: Vector<u64> = Tensor(vec![1, 1, 1, 1, 1, 1, 1, 1, 1], Dim([9]));

//     assert_eq!(&(&v + &w).0[..], &[2, 3, 4, 5, 6, 7, 8, 9, 10]);
// }

//Exercice 11:
//on peut généraliser sur les entiers en utilise des types génériques qui impléments le trait Add
// impl<I> Add<&Vector<I>> for &Vector<I>
// where
//     //I includes all the integers, because the latter implement the trait Add.
//     //I doit aussi implémenter Copy pour pouvoir etre utilisé dans l'itérateur
//     I: Add<Output = I> + Copy,
// {
//     type Output = Vector<I>;

//     fn add(self, rhs: &Vector<I>) -> Self::Output {
//         //assert that the dimensions are coherent with the vector: vec.length = Product(d_i) / d_i \in Dimension
//         if self.1 != rhs.1 {
//             panic!("The provided vectors are not of the same length")
//         }

//         let result_data: Vec<I> = self
//             .0
//             .iter()
//             //permet de fusionner les deux itérateurs rhs et lhs
//             .zip(rhs.0.iter())
//             //on récupére un emprunt des élements
//             .map(|(&a, &b)| a + b)
//             //collect permet de convertir vers un vec
//             .collect();

//         return Tensor(result_data, self.1);
//     }
// }

//Exercice 12
impl<E, D> Add<&Tensor<E, D>> for &Tensor<E, D>
where
    //I includes all the integers, because the latter implement the trait Add.
    //I doit aussi implémenter Copy pour pouvoir etre utilisé dans l'itérateur
    E: Add<Output = E> + Copy,
    //On a besoin d'un ordre sur les dimensions pour pouvoir les comparer
    //On aussi besoin d'implémenter Copy pour pouvoir utiliser une dimension par plusieurs vecteurs
    D: PartialEq + Copy,
{
    type Output = Tensor<E, D>;

    fn add(self, rhs: &Tensor<E, D>) -> Self::Output {
        //assert that the dimensions are coherent with the vector: vec.length = Product(d_i) / d_i \in Dimension
        if self.1 != rhs.1 {
            panic!("The provided vectors are not of the same length")
        }

        let result_data = self
            .0
            .iter()
            //permet de fusionner les deux itérateurs rhs et lhs
            .zip(rhs.0.iter())
            //on récupére un emprunt des élements
            .map(|(&a, &b)| a + b)
            //collect permet de convertir vers un vec
            .collect();

        return Tensor(result_data, self.1);
    }
}

#[test]
fn tensor_add() {
    let v = Tensor(vec![1, 2, 3, 4, 5, 6, 7, 8, 9], Dim([3, 3]));
    let w = Tensor(vec![1, 1, 1, 1, 1, 1, 1, 1, 1], Dim([3, 3]));

    assert_eq!(&(&v + &w).0[..], &[2, 3, 4, 5, 6, 7, 8, 9, 10]);
}

// ===== Exercice 13 =====
// impl<E> Index<[usize; 2]> for Matrix<E> {
//     type Output = E;

//     fn index(&self, index: [usize; 2]) -> &Self::Output {
//         let [i, j] = index;
//         let rows = self.1 .0[0];
//         let cols = self.1 .0[1];
//         if i >= rows || j >= cols {
//             panic!(
//                 "Index out of bounds: matrix is {}x{}, but index was [{}, {}]",
//                 rows, cols, i, j
//             );
//         }
//         let linear_index = i * cols + j;

//         &self.0[linear_index]
//     }
// }

// #[test]
// fn matrix_index() {
//     let m = Tensor(vec![5, 6, 7, 8], Dim([2, 2]));

//     assert_eq!(m[[0, 0]], 5);
//     assert_eq!(m[[0, 1]], 6);
//     assert_eq!(m[[1, 0]], 7);
//     assert_eq!(m[[1, 1]], 8);
// }

// ===== Exercice 14 =====

trait NdIndex: Sized {
    fn offset(&self, dim: Dim<Self>) -> usize;
}

impl NdIndex for [usize; 1] {
    fn offset(&self, dim: Dim<[usize; 1]>) -> usize {
        let [i] = *self;
        if i >= dim.0[0] {
            panic!(
                "Index out of bounds: index {:?} is out of bounds for shape {:?}",
                self, dim
            );
        }
        i
    }
}

impl NdIndex for [usize; 2] {
    fn offset(&self, dim: Dim<[usize; 2]>) -> usize {
        let [i, j] = *self;
        if i >= dim.0[0] || j >= dim.0[1] {
            panic!(
                "Index out of bounds: index {:?} is out of bounds for shape {:?}",
                self, dim
            );
        }
        i * dim.0[1] + j
    }
}

impl NdIndex for [usize; 3] {
    fn offset(&self, dim: Dim<[usize; 3]>) -> usize {
        let [i, j, k] = *self;
        if i >= dim.0[0] || j >= dim.0[1] || k >= dim.0[2] {
            panic!(
                "Index out of bounds: index {:?} is out of bounds for shape {:?}",
                self, dim
            );
        }
        (i * dim.0[1] + j) * dim.0[2] + k
    }
}

//On crée ce trait pour généraliser sur les Dimensions des tensors
//c'est une solution tres générale
trait Dimension<const N: usize> {
    fn shape(&self) -> [usize; N]; // Forme du tenseur
}

impl<const N: usize> Dimension<N> for Dim<[usize; N]> {
    fn shape(&self) -> [usize; N] {
        self.0
    }
}

impl<E, D, const N: usize> Index<[usize; N]> for Tensor<E, D>
where
    D: Dimension<N>, // On suppose que D implémente un trait Dimension<N>
{
    type Output = E;

    fn index(&self, index: [usize; N]) -> &Self::Output {
        // Vérifier que les indices sont valides
        for i in 0..N {
            if index[i] >= self.1.shape()[i] {
                panic!(
                    "Index out of bounds: index {:?} is out of bounds for shape {:?}",
                    index,
                    self.1.shape()
                );
            }
        }

        let mut offset = 0;
        let mut stride = 1;

        for i in (0..N).rev() {
            offset += index[i] * stride;

            stride *= self.1.shape()[i];
        }
        &self.0[offset]
    }
}

#[test]
fn tensor_index() {
    #[rustfmt::skip]
    let v = Tensor(
        vec![
            0, 0,  0, 0,
            0, 0,  0, 0,
            0, 0,  0, 0,

            0, 0,  0, 0,
            0, 0,  0, 0,
            0, 0,  0, 0,

            0, 10, 0, 0,
            0, 0,  0, 0,
            0, 0,  0, 0,
        ],
        Dim([3, 3, 4]),
    );

    assert_eq!(v[[2, 0, 1]], 10);
}

// ===== Exercice 15 =====

struct View<'arr, T, D> {
    data: &'arr [T],
    dim: D,
    stride: D,
}
