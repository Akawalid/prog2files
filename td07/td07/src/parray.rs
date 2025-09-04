use std::{
    cell::{RefCell, RefMut},
    rc::Rc,
};

#[derive(Debug)]
enum PAState<T> {
    Arr(Vec<T>),
    Diff(usize, T, PArray<T>),
}

#[derive(Debug)]
pub struct PArray<T>(Rc<RefCell<PAState<T>>>);

impl<T: std::fmt::Debug> PArray<T> {
    pub fn new(v: Vec<T>) -> Self {
        Self(Rc::new(RefCell::new(PAState::Arr(v))))
    }

    /// Renvoie la valeur de `self` à l'indice `i`.
    pub fn get(&self, i: usize) -> T
    where
        T: Copy,
    {
        todo!()
    }

    /// Renvoie un nouveau tableau persistant avec le même contenu que `self`, sauf à
    /// l'indice `i` qui contient `x`.
    pub fn set(&self, i: usize, x: T) -> Self {
        todo!()
    }

    /// Renvoie la valeur de `self` à l'indice `i`.
    pub fn get_reroot(&self, i: usize) -> T
    where
        T: Copy,
    {
        todo!()
    }

    /// Renvoie un nouveau tableau persistant avec le même contenu que `self`, sauf à
    /// l'indice `i` qui contient `x`.
    pub fn set_reroot(&self, i: usize, x: T) -> Self {
        todo!()
    }

    /// Cette fonction est utilisée dans l'implémentation de `set_reroot` et `get_reroot`.
    fn reroot<'a>(&'a self) -> RefMut<'a, Vec<T>> {
        todo!()
    }
}

#[cfg(test)]
mod tests {
    use super::PArray;

    #[track_caller]
    fn check_parray(a: &PArray<i32>, reference: &[i32]) {
        for (i, x) in reference.iter().enumerate() {
            assert_eq!(
                a.get(i),
                *x,
                "at index {i}: the array contains {:?}, but {:?} was expected",
                a.get(i),
                x
            );
        }
    }

    // #[test]
    // fn parray_no_set() {
    //     let a1 = PArray::new(vec![1, 2, 3]);
    //     let a2 = PArray::new(vec![4, 5, 6]);
    //     check_parray(&a1, &[1, 2, 3]);
    //     check_parray(&a2, &[4, 5, 6]);
    // }

    // #[test]
    // fn parray() {
    //     let a1 = PArray::new(vec![1, 2, 3, 4, 5, 6, 7]);
    //     let a2 = a1.set(0, 8);
    //     let a3 = a1.set(1, 9);
    //     let a4 = a3.set(2, 10);
    //     let a5 = a4.set(3, 11);
    //     let a6 = a5.set(4, 12);
    //     let a7 = a5.set(5, 13);
    //     let a8 = a3.set(6, 14);
    //     check_parray(&a1, &[1, 2, 3, 4, 5, 6, 7]);
    //     check_parray(&a2, &[8, 2, 3, 4, 5, 6, 7]);
    //     check_parray(&a3, &[1, 9, 3, 4, 5, 6, 7]);
    //     check_parray(&a4, &[1, 9, 10, 4, 5, 6, 7]);
    //     check_parray(&a5, &[1, 9, 10, 11, 5, 6, 7]);
    //     check_parray(&a6, &[1, 9, 10, 11, 12, 6, 7]);
    //     check_parray(&a7, &[1, 9, 10, 11, 5, 13, 7]);
    //     check_parray(&a8, &[1, 9, 3, 4, 5, 6, 14]);
    // }
}

#[cfg(test)]
mod tests_reroot {
    use super::PArray;

    #[track_caller]
    fn check_parray(a: &PArray<i32>, reference: &[i32]) {
        for (i, x) in reference.iter().enumerate() {
            assert_eq!(
                a.get_reroot(i),
                *x,
                "at index {i}: the array contains {:?}, but {:?} was expected",
                a.get_reroot(i),
                x
            );
        }
    }

    // #[test]
    // fn parray_no_set() {
    //     let a1 = PArray::new(vec![1, 2, 3]);
    //     let a2 = PArray::new(vec![4, 5, 6]);
    //     check_parray(&a1, &[1, 2, 3]);
    //     check_parray(&a2, &[4, 5, 6]);
    // }

    // #[test]
    // fn parray() {
    //     let a1 = PArray::new(vec![1, 2, 3, 4, 5, 6, 7]);
    //     let a2 = a1.set_reroot(0, 8);
    //     let a3 = a1.set_reroot(1, 9);
    //     let a4 = a3.set_reroot(2, 10);
    //     let a5 = a4.set_reroot(3, 11);
    //     let a6 = a5.set_reroot(4, 12);
    //     let a7 = a5.set_reroot(5, 13);
    //     let a8 = a3.set_reroot(6, 14);
    //     check_parray(&a1, &[1, 2, 3, 4, 5, 6, 7]);
    //     check_parray(&a2, &[8, 2, 3, 4, 5, 6, 7]);
    //     check_parray(&a3, &[1, 9, 3, 4, 5, 6, 7]);
    //     check_parray(&a4, &[1, 9, 10, 4, 5, 6, 7]);
    //     check_parray(&a5, &[1, 9, 10, 11, 5, 6, 7]);
    //     check_parray(&a6, &[1, 9, 10, 11, 12, 6, 7]);
    //     check_parray(&a7, &[1, 9, 10, 11, 5, 13, 7]);
    //     check_parray(&a8, &[1, 9, 3, 4, 5, 6, 14]);
    // }
}
