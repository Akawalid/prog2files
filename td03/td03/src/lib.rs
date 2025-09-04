#![allow(dead_code, unused_imports, unused_variables)]

// ===========================================================
// ================= Partie 1 : Échauffement =================
// ===========================================================

// Les fonctions marquées #[test] servent à tester votre implémentation, avec la commande `cargo test`.
// Elles sont à décommenter au fur et à mesure.

// ===== Exercice 1 =====
//EXERCICE 1
pub struct Point {
    pub x: f64,
    pub y: f64,
    pub z: f64,
}

#[test]
fn point() {
    let _ = Point {
        x: 5.0,
        y: 2.0,
        z: 1.0,
    };
}

// ===== Exercice 2 =====
impl Point {
    pub const ZERO: Point = Point {
        x: 0.0,
        y: 0.0,
        z: 0.0,
    };
}

#[test]
fn test_zero() {
    let p = Point::ZERO;
    assert_eq!(0.0, p.x + p.y + p.z);
}

// ===== Exercice 3 =====
pub fn new_normed(x: f64, y: f64, z: f64) -> Point {
    let mag = (x * x + y * y + z * z).sqrt();
    Point {
        x: x / mag,
        y: y / mag,
        z: z / mag,
    }
}

#[test]
fn test_normed() {
    let p = new_normed(0.0, 3.5, 0.0);

    assert_eq!(p.x, 0.0);
    assert_eq!(p.y, 1.0);
    assert_eq!(p.z, 0.0);
}

// //===== Exercice 4 //=====
impl Point {
    pub fn dot(&self, other: &Point) -> f64 {
        self.x * other.x + self.y * other.y + self.z * other.z
    }

    pub fn cross(&self, other: &Point) -> Point {
        Point {
            x: self.y * other.z - self.z * other.y,
            y: self.z * other.x - self.x * other.z,
            z: self.x * other.y - self.y * other.x,
        }
    }
}

#[test]
fn test_dot_cross() {
    let p1 = Point {
        x: 1.0,
        y: 2.0,
        z: 3.0,
    };
    let p2 = Point {
        x: 2.0,
        y: 0.5,
        z: 1.0,
    };
    let dot = p1.dot(&p2);
    assert_eq!(dot, 6.0);
    let cross = p1.cross(&p2);
    assert_eq!(cross.x, 0.5);
    assert_eq!(cross.y, 5.0);
    assert_eq!(cross.z, -3.5);
}

//===== Exercice 5 //=====
pub fn concat(v1: Vec<i32>, v2: Vec<i32>) -> Vec<i32> {
    let mut vec: Vec<i32> = v1;

    for e in v2 {
        vec.push(e);
    }

    vec
}

#[test]
fn test_concat() {
    let v1 = vec![1, 2, 3, 4];
    let v2 = vec![5, 6, 7, 8];

    assert_eq!(concat(v1, v2), vec![1, 2, 3, 4, 5, 6, 7, 8]);
}

//===== Exercice 6 //=====
fn concat2(v1: &mut Vec<i32>, v2: &Vec<i32>) {
    for e in v2 {
        v1.push(*e)
    }
}

#[test]
fn test_concat2() {
    let mut v1 = vec![1, 2, 3, 4];
    let v2 = vec![5, 6, 7, 8];
    concat2(&mut v1, &v2);
    assert_eq!(v1, vec![1, 2, 3, 4, 5, 6, 7, 8]);
    assert_eq!(v2, vec![5, 6, 7, 8]);
}
//===== Exercice 7 =====

//===== Exercice 8 =====
/*
1.On ne peut pas l'implémenter car cela violerait les règles du système de propriété (ownership) de Rust,
ne respect pas l'invariant alias XOR mutabilité.

2.Cela est du au fait que les entités de type T en rust ne euvent y avoir qu'un seul et unique propriétaire.
3.On doit imposer à T d'implementer le Trait Copy.
*/
//===== Exercice 9 =====

fn insertion_sort(v: &mut Vec<i32>) {
    let mut i = 0;
    while i < v.len() {
        let mut j = i;
        while j > 0 {
            if v[j] < v[j - 1] {
                v[j] = v[j] + v[j - 1];
                v[j - 1] = v[j] - v[j - 1];
                v[j] = v[j] - v[j - 1];
            }
            j = j - 1;
        }
        i = i + 1;
    }
}

#[test]
fn test_sort() {
    let mut v = vec![9, 8, 7, 6, 5, 4, 3, 2, 1];

    insertion_sort(&mut v);

    assert_eq!(v, vec![1, 2, 3, 4, 5, 6, 7, 8, 9]);
}

// ===========================================================
// ==================== Partie 3 : Arbres ====================
// ===========================================================

// Un type opaque de valeur, avec suivi de la possession
mod private {
    #[derive(PartialEq, Eq, Debug)]
    pub struct Value(u64);

    impl Value {
        pub fn new(v: u64) -> Self {
            Value(v)
        }
    }
}
use core::error;

use private::Value;

#[derive(PartialEq, Eq, Debug)]
pub struct Node {
    left: BST,
    key: u64,
    val: Value,
    right: BST,
}

#[derive(PartialEq, Eq, Debug)]
pub enum BST {
    Leaf,
    Node(Box<Node>),
}

// ===== Exercice 13 =====

impl BST {
    fn new() -> BST {
        BST::Leaf
    }
}

#[test]
fn test_new() {
    assert_eq!(BST::new(), BST::Leaf)
}

// ===== Exercice 14 =====
impl BST {
    fn find<'a>(&'a self, k: u64) -> Option<&'a Value> {
        match self {
            BST::Leaf => None,
            BST::Node(n) => {
                if k == n.key {
                    Some(&n.val)
                } else if k < n.key {
                    (&n.left).find(k)
                } else {
                    (&n.right).find(k)
                }
            }
        }
    }
}
#[test]
fn test_find() {
    let b = BST::Node(Box::new(Node {
        left: BST::Node(Box::new(Node {
            left: BST::Leaf,
            key: 3,
            val: Value::new(2),
            right: BST::Leaf,
        })),
        key: 4,
        val: Value::new(6),
        right: BST::Leaf,
    }));

    assert_eq!(b.find(5), None);
    assert_eq!(b.find(4), Some(&Value::new(6)));
}

// ===== Exercice 15 =====
impl BST {
    fn find_mut<'a>(&'a mut self, k: u64) -> Option<&'a mut Value> {
        match self {
            BST::Leaf => None,
            BST::Node(n) => {
                if k == n.key {
                    Some(&mut n.val)
                } else if k < n.key {
                    (&mut n.left).find_mut(k)
                } else {
                    (&mut n.right).find_mut(k)
                }
            }
        }
    }
}
#[test]
fn test_find_mut() {
    let mut b = BST::Node(Box::new(Node {
        left: BST::Node(Box::new(Node {
            left: BST::Leaf,
            key: 3,
            val: Value::new(2),
            right: BST::Leaf,
        })),
        key: 4,
        val: Value::new(6),
        right: BST::Leaf,
    }));

    let v = b.find_mut(4).unwrap();

    *v = Value::new(10);
    assert_eq!(b.find(4), Some(&Value::new(10)));
}

// ===== Exercice 16 =====

impl BST {
    fn insert(&mut self, k: u64, v: Value) -> Option<Value> {
        match self {
            BST::Leaf => {
                *self = BST::Node(Box::new(Node {
                    key: k,
                    left: BST::Leaf,
                    val: v,
                    right: BST::Leaf,
                }));
                None
            }
            BST::Node(n) => {
                if k == n.key {
                    Some(std::mem::replace(&mut n.val, v))
                } else if k < n.key {
                    (&mut n.left).insert(k, v)
                } else {
                    (&mut n.right).insert(k, v)
                }
            }
        }
    }
}
#[test]
fn test_insert() {
    let mut b1 = BST::Leaf;

    b1.insert(3, Value::new(2));
    b1.insert(2, Value::new(5));

    assert_eq!(b1.find(3), Some(&Value::new(2)));
    assert_eq!(b1.find(2), Some(&Value::new(5)));
}

// ===========================================================
// ================== Partie 4 : Itérateurs ==================
// ===========================================================
// ===== Exercice 17 =====
struct IterDrain {
    cur: BST,
    stack: Vec<(u64, Value, BST)>,
}

impl BST {
    //Since it an iterator of type Drain,the ownership of BST passes to the iterator once created, it
    //has no meaning to keep a reference to a BST while using a drain iterator.
    fn into_iter(self) -> IterDrain {
        IterDrain {
            cur: self,
            stack: Vec::new(),
        }
    }
}

impl Iterator for IterDrain {
    type Item = (u64, Value);

    fn next(&mut self) -> Option<Self::Item> {
        while self.cur != BST::Leaf {
            if let BST::Node(n) = &mut self.cur {
                self.stack.push((
                    n.key,
                    std::mem::replace(&mut n.val, Value::new(0)),
                    std::mem::replace(&mut n.right, BST::Leaf),
                ));

                self.cur = std::mem::replace(&mut n.left, BST::Leaf);
            }
        }

        if let Some((k, v, r)) = self.stack.pop() {
            self.cur = r;
            Some((k, v))
        } else {
            None
        }
    }
}

#[test]
fn test_iter_drain() {
    let b = BST::Node(Box::new(Node {
        left: BST::Node(Box::new(Node {
            left: BST::Leaf,
            key: 3,
            val: Value::new(2),
            right: BST::Leaf,
        })),
        key: 4,
        val: Value::new(6),
        right: BST::Leaf,
    }));
    let mut map = std::collections::HashMap::new();
    for (k, v) in b.into_iter() {
        map.insert(k, v);
    }
    assert_eq!(map[&3], Value::new(2));
    assert_eq!(map[&4], Value::new(6));
}

// ===== Exercice 18 =====
struct IterImmut<'a> {
    cur: &'a BST,
    //A simpler method for Vec, it suits more this case
    stack: Vec<&'a BST>,
}

impl BST {
    fn iter(&self) -> IterImmut {
        IterImmut {
            cur: self,
            stack: Vec::new(),
        }
    }
}

impl<'a> Iterator for IterImmut<'a> {
    type Item = (&'a u64, &'a Value);

    fn next(&mut self) -> Option<Self::Item> {
        while *self.cur != BST::Leaf {
            if let BST::Node(n) = self.cur {
                self.stack.push(self.cur);
                self.cur = &n.left;
            }
        }

        if let Some(BST::Node(n)) = self.stack.pop() {
            self.cur = &n.right;
            Some((&n.key, &n.val))
        } else {
            None
        }
    }
}

#[test]
fn test_iter_immut() {
    let b = BST::Node(Box::new(Node {
        left: BST::Node(Box::new(Node {
            left: BST::Leaf,
            key: 3,
            val: Value::new(2),
            right: BST::Leaf,
        })),
        key: 4,
        val: Value::new(6),
        right: BST::Leaf,
    }));
    let mut map = std::collections::HashMap::new();
    for (k, v) in b.iter() {
        map.insert(*k, v);
    }
    assert_eq!(map[&3], &Value::new(2));
    assert_eq!(map[&4], &Value::new(6));
}

// ===== Exercice 19 =====
// #[test]
// fn test_iter_mut() {
//     let mut b = BST::Node(Box::new(Node {
//         left: BST::Node(Box::new(Node {
//             left: BST::Leaf,
//             key: 3,
//             val: Value::new(2),
//             right: BST::Leaf,
//         })),
//         key: 4,
//         val: Value::new(6),
//         right: BST::Leaf,
//     }));
//     let mut map = std::collections::HashMap::new();
//     for (k, v) in b.iter_mut() {
//         map.insert(*k, v);
//     }
//     assert_eq!(map[&3], &Value::new(2));
//     assert_eq!(map[&4], &Value::new(6));
// }
