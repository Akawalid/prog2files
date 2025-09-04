use std::cell::{Cell, Ref, RefCell};

// === Exercice 1 ===

struct Counter(Cell<i32>);

impl Counter {
    fn new() -> Counter {
        Counter(Cell::new(0))
    }

    fn incr(&self) {
        self.0.set(self.0.get() + 1);
    }

    fn get(&self) -> i32 {
        self.0.get()
    }
}

#[test]
fn counter() {
    let c = Counter::new();
    assert_eq!(c.get(), 0);
    c.incr();
    assert_eq!(c.get(), 1);
    c.incr();
    c.incr();
    assert_eq!(c.get(), 3);
}

// === Exercice 2 ===

enum ThunkInner<T, F> {
    Waiting(F),
    Value(T),
}

pub struct Thunk<T, F>(RefCell<ThunkInner<T, F>>);

impl<T, F: Fn() -> T> Thunk<T, F> {
    pub fn new(f: F) -> Self {
        Thunk(RefCell::new(ThunkInner::Waiting(f)))
    }

    pub fn force(&self) -> T
    where
        T: Clone,
    {
        let rm = &mut *self.0.borrow_mut();
        match rm {
            ThunkInner::Waiting(f) => {
                let v = f();
                *rm = ThunkInner::Value(v.clone());
                v
            }
            ThunkInner::Value(v) => v.clone(),
        }
    }
    // === Exercice 3 ===
    /*
        On ne va pas pouvoir renvoyer une référence au contenu de RefCell, car on ne pourra plus
        déverrouiller après le premier borrow_mut. En maintenant une référence vers le contenu directement,
        depuis l'exterieur, empechera d'appeler drop sur RefMut ce qui empêchera tout nouvel emprunt
        (mutable ou immutable)
    */

    pub fn force2(&self) -> Ref<'_, T> {
        let mut rm = self.0.borrow_mut();
        let pointer = &mut *rm;
        match pointer {
            ThunkInner::Waiting(f) => {
                let v = f();
                *pointer = ThunkInner::Value(v);
            }
            _ => (),
        }
        drop(rm);

        Ref::map(self.0.borrow(), |x| {
            if let ThunkInner::Value(v) = x {
                v
            } else {
                panic!("Expected a value")
            }
        })
    }
}

#[test]
fn thunk_force() {
    let s = String::from("hello");
    let thunk = Thunk::new(|| s.clone() + ", world!");

    assert_eq!(thunk.force(), "hello, world!");
    assert_eq!(thunk.force(), "hello, world!");
}

#[test]
fn thunk_force2() {
    let s = String::from("hello");
    let thunk = Thunk::new(|| s.clone() + ", world!");

    assert_eq!(*thunk.force2(), "hello, world!");
    assert_eq!(*thunk.force2(), "hello, world!");
}
