use std::cell::Cell;
use std::cell::UnsafeCell;
use std::ops::Deref;
use std::ops::DerefMut;
pub struct RefCell<T> {
    inner: UnsafeCell<T>,
    lock: Cell<bool>,
    alias_cpt: Cell<usize>, //si single thread usage, we won't really need to wrape it in Cell, I think..
}

pub struct Ref<'a, T>(&'a RefCell<T>);
pub struct RefMut<'a, T>(&'a RefCell<T>);

/*
Exercice 7:
    // Si on le fait comme ça, on perd l'invariant alias XOR mut, on ne pourra pas avoir
    // plusieurs variables mutables, car cela revient à utiliser directement &mut et &, c'est
    // strictement équivalent.
*/

impl<T> RefCell<T> {
    pub fn new(value: T) -> Self {
        RefCell {
            inner: UnsafeCell::new(value),
            lock: Cell::new(false),
            alias_cpt: Cell::new(0),
        }
    }

    pub fn borrow(&self) -> Ref<'_, T> {
        if self.lock.get() {
            panic!("Can not borrow an immutable object which is borrowd as mutable");
        }
        self.alias_cpt.set(self.alias_cpt.get() + 1);
        Ref(self)
    }

    pub fn borrow_mut(&self) -> RefMut<'_, T> {
        if self.lock.get() || self.alias_cpt.get() > 0 {
            panic!("Can not borrow a locked object");
        }
        self.lock.set(true);
        RefMut(self)
    }
}

impl<'a, T> Deref for Ref<'a, T> {
    type Target = T;

    fn deref(&self) -> &Self::Target {
        unsafe { &*self.0.inner.get() }
    }
}

impl<'a, T> Deref for RefMut<'a, T> {
    type Target = T;

    fn deref(&self) -> &Self::Target {
        unsafe { &*self.0.inner.get() }
    }
}

// Existing DerefMut implementation
impl<'a, T> DerefMut for RefMut<'a, T> {
    fn deref_mut(&mut self) -> &mut Self::Target {
        unsafe { &mut *self.0.inner.get() }
    }
}

impl<'a, T> Drop for Ref<'a, T> {
    fn drop(&mut self) {
        if self.0.alias_cpt.get() > 0 {
            self.0.alias_cpt.set(self.0.alias_cpt.get() - 1)
        }
    }
}

impl<'a, T> Drop for RefMut<'a, T> {
    fn drop(&mut self) {
        assert!(self.0.alias_cpt.get() == 0);
        self.0.lock.set(false)
    }
}

#[cfg(test)]
mod tests {
    use super::RefCell;

    #[test]
    fn ref_cell() {
        let r = RefCell::new(1);

        assert_eq!(*r.borrow(), 1);
        *r.borrow_mut() = 4;
        assert_eq!(*r.borrow(), 4);
        *r.borrow_mut() = 2;
        assert_eq!(*r.borrow(), 2);
    }

    #[should_panic]
    #[test]
    fn borrow_double_mut() {
        let r = RefCell::new(0);

        let _ref1 = r.borrow_mut();
        let _ref2 = r.borrow_mut();
    }

    #[should_panic]
    #[test]
    fn borrow_immut_and_mut() {
        let r = RefCell::new(0);

        let _ref1 = r.borrow();
        let _ref2 = r.borrow_mut();
    }

    #[test]
    fn borrow_double_immut() {
        let r = RefCell::new(0);

        let ref1 = r.borrow();
        let ref2 = r.borrow();

        assert_eq!(*ref1, 0);
        assert_eq!(*ref2, 0);
    }
}
