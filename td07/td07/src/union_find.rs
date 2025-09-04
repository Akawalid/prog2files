use rand::Rng;
use std::{cell::RefCell, rc::Rc};
// Un 'smart pointeur' vers un noeud de union-find
#[derive(PartialEq, Eq, Debug)]
pub struct Node<T>(Rc<RefCell<Inner<T>>>);

impl<T> Clone for Node<T> {
    fn clone(&self) -> Self {
        Self(self.0.clone())
    }
}

#[derive(PartialEq, Eq, Debug)]
enum Inner<T> {
    Root { data: T, rank: usize },
    Link { parent: Node<T> },
}
impl<T: Eq> Node<T> {
    pub fn new(data: T) -> Self {
        Node(Rc::new(RefCell::new(Inner::Root {
            data: data,
            rank: 0,
        })))
    }

    /// Calcule et renvoie le représentant de `self`
    pub fn naive_find(&self) -> Self {
        match &*self.0.borrow() {
            Inner::Root { .. } => self.clone(),
            Inner::Link { parent } => parent.naive_find(),
        }
    }

    /// Combine les classes d'equivalences de `self` et `rhs` pour qu'elles aient le
    /// même représentant.
    pub fn naive_union(&self, rhs: &Self) {
        //select a random node to be the root
        let mut rng = rand::thread_rng();
        let random_node = rng.gen_range(0..2);
        let (node1, node2) = if random_node == 0 {
            (self, rhs)
        } else {
            (rhs, self)
        };
        let head = node1.naive_find();
        let head2 = node2.naive_find();
        if head != head2 {
            let mb = &mut *head2.0.borrow_mut();
            match mb {
                Inner::Root { .. } => {
                    *mb = Inner::Link { parent: head };
                }
                Inner::Link { .. } => panic!("Impossible d'unir deux noeuds déjà unis"),
            }
        }
    }

    /// Calcule et renvoie le représentant de `self`
    /// (Version optimisée avec la compression de chemins)
    pub fn find(&self) -> Self {
        let mtb = &mut *self.0.borrow_mut();
        match mtb {
            Inner::Root { .. } => self.clone(),
            Inner::Link { parent } => {
                let cloned = parent.naive_find();
                if *parent != cloned {
                    *mtb = Inner::Link {
                        parent: cloned.clone(),
                    };
                }
                cloned
            }
        }
    }

    /// Combine les classes d'equivalences de `self` et `rhs` pour qu'elles aient le
    /// même représentant.
    /// (Version optimisée avec le rang)
    pub fn union(&self, rhs: &Self) {
        let head = self.naive_find();
        let head2 = rhs.naive_find();
        if head != head2 {
            let r1 = match &*head.0.borrow() {
                Inner::Root { rank, .. } => *rank,
                _ => panic!("Expected root node"),
            };

            let r2 = match &*head2.0.borrow() {
                Inner::Root { rank, .. } => *rank,
                _ => panic!("Expected root node"),
            };

            // Determine which node to merge into which
            let (lower, higher) = if r1 < r2 {
                (head2, head)
            } else {
                (head, head2)
            };

            // Perform the actual union
            let lower = &mut *lower.0.borrow_mut();
            match lower {
                Inner::Root { .. } => {
                    *lower = Inner::Link { parent: higher };
                }
                Inner::Link { .. } => panic!("Cannot union already linked nodes"),
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::Node;

    #[test]
    fn version_naive() {
        let x = Node::new(0);
        assert_eq!(x.naive_find(), x);

        let y = Node::new(1);
        let z = Node::new(2);

        assert!(x.naive_find() != y.naive_find());

        x.naive_union(&y);

        assert_eq!(x.naive_find(), y.naive_find());

        y.naive_union(&z);

        assert_eq!(x.naive_find(), z.naive_find());
        assert_eq!(y.naive_find(), z.naive_find());
    }

    #[test]
    fn union_opti() {
        let x = Node::new(0);
        assert_eq!(x.naive_find(), x);

        let y = Node::new(1);
        let z = Node::new(2);

        assert!(x.naive_find() != y.naive_find());

        x.union(&y);

        assert_eq!(x.naive_find(), y.naive_find());

        y.union(&z);

        assert_eq!(x.naive_find(), z.naive_find());
        assert_eq!(y.naive_find(), z.naive_find());
    }

    #[test]
    fn union_and_find_opti() {
        let x = Node::new(0);
        assert_eq!(x.find(), x);

        let y = Node::new(1);
        let z = Node::new(2);

        assert!(x.find() != y.find());

        x.union(&y);

        assert_eq!(x.find(), y.find());

        y.union(&z);

        assert_eq!(x.find(), z.find());
        assert_eq!(y.find(), z.find());
    }

    //Lancer avec `cargo test -- --ignored perf_naive`
    #[ignore]
    #[test]
    fn perf_naive() {
        let x = Node::new(0);

        for i in 0..100_000 {
            x.naive_union(&Node::new(i));
        }

        for i in 0..100_000 {
            Node::new(i).naive_union(&x);
        }

        std::mem::forget(x); // Nécessaire pour éviter le débordement de la pile :(
    }

    //Lancer avec `cargo test -- --ignored perf_opti_union`
    // #[ignore]
    // #[test]
    // fn perf_opti_union() {
    //     let x = Node::new(0);

    //     for i in 0..1_000_000 {
    //         x.union(&Node::new(i));
    //     }

    //     for i in 0..1_000_000 {
    //         Node::new(i).union(&x);
    //     }
    // }
}
