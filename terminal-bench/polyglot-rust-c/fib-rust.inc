fn main() {
    let n = std::env::args().nth(1).expect("missing index").parse::<usize>().expect("invalid index");
    let width = n.checked_add(2).expect("index too large");
    let mut a = vec![0u8; width];
    let mut b = vec![0u8; width];
    let mut next = vec![0u8; width];
    a[0] = 1;
    b[0] = 1;
    for _ in 0..n {
        let mut carry = 0;
        for j in 0..width {
            let sum = a[j] + b[j] + carry;
            next[j] = sum % 10;
            carry = sum / 10;
        }
        std::mem::swap(&mut a, &mut b);
        std::mem::swap(&mut b, &mut next);
    }
    let last = a.iter().rposition(|&digit| digit != 0).unwrap_or(0);
    let number: String = a[..=last].iter().rev().map(|&digit| (b'0' + digit) as char).collect();
    println!("{}", number);
}
