use std::{any::{Any, type_name}, fmt::Debug};
// === Exercice 1 ===

pub struct SomeVec(Vec<Box<dyn Any>>);

impl SomeVec{
    pub fn new() -> Self {
        SomeVec(Vec::new())
    }

    // Need 'static here for... reasons
    pub fn push<T: 'static>(&mut self, value: T) {
        self.0.push(Box::new(value))
    }

    pub fn len(&self) -> usize {
        self.0.len()
    }
}

#[test]
fn multi_vec() {
    let mut my_vec = SomeVec::new();
    assert_eq!(my_vec.len(), 0);
    my_vec.push(Box::new(1i32));
    assert_eq!(my_vec.len(), 1);
    my_vec.push(Box::new("42"));
    assert_eq!(my_vec.len(), 2);
    my_vec.push(Box::new(false));
    assert_eq!(my_vec.len(), 3);
}

// === Exercice 2 ===

impl SomeVec {
    pub fn pop(&mut self) -> Option<Box<dyn Any>>
    {
        self.0.pop()
    }
}

pub fn last_elem_is_int(v: &SomeVec) -> bool {
    match v.0.last() {
        Some(e) => e.is::<i32>(),
        _ => false
    }
}

#[test]
fn last_elem_int() {
    let mut v = SomeVec::new();
    v.push(3);
    v.push("hello");
    v.push(true);
    assert!(!last_elem_is_int(&v));
    v.pop();
    assert!(!last_elem_is_int(&v));
    v.pop();
    assert!(last_elem_is_int(&v));
}

// === Exercice 3 ===

pub fn printable_vec(v: &Vec<Box<dyn Debug>>) {
    for e in v.into_iter(){
        println!("{:?}", e);
    }
}

// === Exercice 4 ===
/*
Puisque le type Assoc est quelconque, donc on peut le substituer à un type non Boxé, 
ce qui générera des problèmes de compilation, car le compilateur ne sera pas capable 
de savoir la taille des élements renvoyé par into_assoc statiquement.
*/
pub trait Foo {
    type Assoc;

    fn into_assoc(self) -> Self::Assoc;
}

impl Foo for i64 {
    type Assoc = i64;
    fn into_assoc(self) -> Self::Assoc {
        self
    }
}
impl Foo for i32 {
    type Assoc = i64;
    fn into_assoc(self) -> Self::Assoc {
        self.into()
    }
}

pub fn fixme(b: bool) -> Box<dyn Foo<Assoc = i64>> {
    if b {
        Box::new(1i32)
    } else {
        Box::new(1i64)
    }
}

// === Exercice 5 ===

fn wont_compile<I: Iterator+'static>(x: I, b: bool) -> Box<dyn Iterator<Item = I::Item>> 
{
    if b {
        Box::new(x)
    } else {
        Box::new(x.skip(5))
    }
}
