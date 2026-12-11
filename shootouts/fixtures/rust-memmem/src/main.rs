use std::hint::black_box;

fn search(haystack: &[u8], needle: &[u8]) -> Option<usize> {
    memchr::memmem::find(haystack, needle)
}

fn main() {
    let mut haystack = [0u8; 65_536];
    for (index, byte) in haystack.iter_mut().enumerate() {
        *byte = if index & 1 == 0 { b'a' } else { b'b' };
    }
    let needle = b"aa";
    let search: fn(&[u8], &[u8]) -> Option<usize> = search;
    let mut found = 0u64;
    for _ in 0..10_000 {
        // Match the C fixture's volatile function pointer and prevent hoisting.
        let call = unsafe { std::ptr::read_volatile(&search) };
        found += call(black_box(&haystack), black_box(needle)).is_some() as u64;
    }
    println!("{found}");
}
