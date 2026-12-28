use std::collections::{HashMap, HashSet};
use std::env;
use std::fs;
use std::io::{self, Write};

fn count_occurrences(haystack: &str, needle: &str) -> usize {
    if needle.is_empty() { return 0; }
    let mut total = 0usize;
    for line in haystack.split('\n') {
        let (b, n) = (line.as_bytes(), needle.as_bytes());
        let mut i = 0usize;
        while i + n.len() <= b.len() {
            if &b[i..i + n.len()] == n { total += 1; i += n.len(); } else { i += 1; }
        }
    }
    total
}

fn striped(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut q = false; let mut e = false;
    for c in s.chars() {
        if q {
            if e { e = false; }
            else if c == '\\' { e = true; }
            else if c == '"' { q = false; }
        } else if c == '"' { q = true; }
        else { out.push(c); }
    }
    out
}
fn cnt(s: &str, ch: char) -> usize { s.chars().filter(|&c| c == ch).count() }
fn adep(s: &str) -> i32 { let t = striped(s); cnt(&t, '[') as i32 - cnt(&t, ']') as i32 }
fn odep(s: &str) -> i32 { let t = striped(s); cnt(&t, '{') as i32 - cnt(&t, '}') as i32 }

fn keyof(l: &str) -> Option<String> {
    let a = l.find('"')?;
    let rest = &l[a + 1..];
    let b = rest.find('"')?;
    let key = &rest[..b];
    if key.is_empty() || !key.chars().all(|c| c.is_ascii_alphanumeric() || c == '_') { return None; }
    let tail = &rest[b + 1..];
    let t = tail.trim_start_matches(|c| c == ' ' || c == '\t');
    if !t.starts_with(':') { return None; }
    let t = t[1..].trim_start_matches(|c| c == ' ' || c == '\t');
    if t.starts_with('[') || t.starts_with('{') { Some(key.to_string()) } else { None }
}

fn slots_lines(lines: &[String], mode: &str, chain: &str, keys: &str, pkgs: &[String]) -> Vec<(String, String)> {
    let want: HashSet<&str> = keys.split_whitespace().collect();
    let mut res = Vec::new();
    for pkg in pkgs {
        let mut done: HashSet<String> = HashSet::new();
        let mut miss: Vec<String> = Vec::new();
        let mut i = 0usize;
        while i < lines.len() {
            let k = match keyof(&lines[i]) { Some(v) => v, None => { i += 1; continue; } };
            if !want.contains(k.as_str()) || done.contains(&k) { i += 1; continue; }
            done.insert(k.clone());
            let squ = lines[i].contains("\"\t:") || {
                let t = &lines[i][lines[i].find(':').unwrap_or(0)..];
                t.trim_start_matches(':').trim_start().starts_with('[')
            };
            let mut d = if squ { adep(&lines[i]) } else { odep(&lines[i]) };
            let mut txt = lines[i].clone();
            let mut j = i;
            while d > 0 && j + 1 < lines.len() {
                j += 1;
                txt.push('\n'); txt.push_str(&lines[j]);
                d += if squ { adep(&lines[j]) } else { odep(&lines[j]) };
            }
            if !txt.contains(&format!("\"{}\"", pkg)) { miss.push(k.clone()); }
            i = j + 1;
        }
        if mode == "gman" {
            let mut hasblk = false; let mut hasres = false;
            for l in lines {
                if l.contains("\"\t:") || l.contains(": {") || l.contains("\":{") || l.contains("\" : {") {
                    // 近似 awk 的 /"[ \t]*:[ \t]*\{/
                }
                if let Some(c) = l.find(':') {
                    let t = l[c + 1..].trim_start();
                    if t.starts_with('{') && l[..c].contains(&format!("\"{}\"", pkg)) { hasblk = true; }
                }
                if l.contains("\"resv1\"") && l.contains(pkg.as_str()) { hasres = true; }
            }
            if !hasblk { miss.push("<精确块>".to_string()); }
            if chain == "2.0" && !hasres { miss.push("<resv1>".to_string()); }
        }
        let hit = done.iter().filter(|k| !miss.contains(k)).count();
        let mut out = String::new();
        if hit < 5 { out.push_str(&format!("MISS <关键键命中过少:{}>\n", hit)); }
        for m in &miss { out.push_str("MISS "); out.push_str(m); out.push('\n'); }
        res.push((pkg.clone(), if out.is_empty() { "OK".to_string() } else { out.trim_end().replace('\n', " | ") }));
    }
    res
}

fn in20_lines(lines: &[&str], pkgs: &[String]) -> Vec<(String, usize)> {
    let keyre = ["\"ofrc_2_0_white_list\"", "\"osr_2_0_white_list\"", "\"gcd_white_list\"", "\"dapr_white_list_v2\"", "\"default_vulkan_list\""];
    let mut res = Vec::new();
    for pkg in pkgs {
        let mut inside = false; let mut d = 0i32; let mut n = 0usize;
        for l in lines {
            let t = striped(l);
            if !inside && keyre.iter().any(|k| {
                let tt = t.trim_start_matches(|c| c == ' ' || c == '\t');
                tt.starts_with(k) && tt[k.len()..].trim_start().starts_with(':')
                    && tt[k.len()..].trim_start().trim_start_matches(':').trim_start().starts_with('[')
            }) { inside = true; }
            if inside && l.contains(pkg.as_str()) { n += 1; }
            if inside {
                d += cnt(&t, '[') as i32 - cnt(&t, ']') as i32;
                if d <= 0 { inside = false; }
            }
        }
        res.push((pkg.clone(), n));
    }
    res
}


fn arrkey(l: &str) -> Option<String> {
    let a = l.find('"')?;
    let rest = &l[a + 1..];
    let b = rest.find('"')?;
    let key = &rest[..b];
    let tail = &rest[b + 1..];
    let t = tail.trim_start_matches(|c| c == ' ' || c == '\t');
    if !t.starts_with(':') { return None; }
    let t = t[1..].trim_start();
    if t.starts_with('[') { Some(key.to_string()) } else { None }
}
fn blockkey(l: &str) -> bool {
    if let Some(c) = l.find(':') {
        if l[c + 1..].trim_start().starts_with('{') { return true; }
    }
    false
}
fn in_array_key(lines: &[String], keys: &[&str], pkg: &str) -> bool {
    let needle = format!("\"{}\"", pkg);
    let mut i = 0usize;
    while i < lines.len() {
        let k = match arrkey(&lines[i]) { Some(v) => v, None => { i += 1; continue; } };
        if keys.contains(&k.as_str()) {
            let mut d = adep(&lines[i]);
            let mut txt = lines[i].clone();
            let mut j = i;
            while d > 0 && j + 1 < lines.len() {
                j += 1; txt.push('\n'); txt.push_str(&lines[j]); d += adep(&lines[j]);
            }
            if txt.contains(&needle) { return true; }
            i = j + 1;
        } else { i += 1; }
    }
    false
}
fn detect_lines(g: &[String], m: &[String], pkgs: &[String]) -> Vec<(String, String, String)> {
    let mut all = String::with_capacity(g.iter().map(|x| x.len()).sum::<usize>() + m.iter().map(|x| x.len()).sum::<usize>());
    for l in g.iter().chain(m.iter()) { all.push_str(l); all.push('\n'); }
    let k20 = ["ofrc_2_0_white_list", "osr_2_0_white_list", "gcd_white_list", "dapr_white_list_v2", "default_vulkan_list"];
    let k10 = ["ofrc_1_0_white_list", "osr_1_0_white_list"];
    let mut res = Vec::new();
    for pkg in pkgs {
        let needle = format!("\"{}\"", pkg);
        if !all.contains(&needle) { res.push((pkg.clone(), "2.0".into(), "新建".into())); continue; }
        let mut shape = "";
        let mut i = 0usize;
        while i < m.len() {
            if blockkey(&m[i]) && m[i].contains(&needle) {
                let mut d = odep(&m[i]);
                let mut txt = m[i].clone();
                let mut j = i;
                while d > 0 && j + 1 < m.len() {
                    j += 1; txt.push('\n'); txt.push_str(&m[j]); d += odep(&m[j]);
                }
                if txt.contains("\"frameEr\"") { shape = "2.0"; }
                else if txt.contains("\"frameFirst\"") { shape = "1.0"; }
                i = j + 1;
                if !shape.is_empty() { break; }
            } else { i += 1; }
        }
        let a20 = in_array_key(&g, &k20, pkg);
        let a10 = in_array_key(&g, &k10, pkg);
        let ch = if shape == "2.0" || a20 { "2.0" }
                 else if shape == "1.0" || a10 { "1.0" } else { "2.0" };
        res.push((pkg.clone(), ch.into(), "补全".into()));
    }
    res
}


fn balance_ok(lines: &[String]) -> bool {
    let mut q = false; let mut e = false; let mut b = 0i32; let mut s = 0i32; let mut n = 0usize;
    for l in lines {
        n += 1;
        for c in l.chars() {
            if q { if e { e = false; } else if c == '\\' { e = true; } else if c == '"' { q = false; } }
            else if c == '"' { q = true; }
            else if c == '{' { b += 1; } else if c == '}' { b -= 1; }
            else if c == '[' { s += 1; } else if c == ']' { s -= 1; }
        }
    }
    n >= 5 && !q && b == 0 && s == 0
}
fn read_lines(f: &str) -> Vec<String> {
    fs::read_to_string(f).unwrap_or_default().split('\n').map(|s| s.trim_end_matches('\r').to_string()).collect()
}
fn audit(og: &str, om: &str, pg: &str, pm: &str, k2g: &str, k1g: &str, k2m: &str, k1m: &str,
         p2: &str, p1: &str) -> String {
    let ogl = read_lines(og); let oml = read_lines(om);
    let pgl = read_lines(pg); let pml = read_lines(pm);
    let mut ogfull = String::new(); let mut omfull = String::new();
    let mut pgfull = String::new(); let mut pmfull = String::new();
    for l in &ogl { ogfull.push_str(l); ogfull.push('\n'); }
    for l in &oml { omfull.push_str(l); omfull.push('\n'); }
    for l in &pgl { pgfull.push_str(l); pgfull.push('\n'); }
    for l in &pml { pmfull.push_str(l); pmfull.push('\n'); }
    let p2v: Vec<String> = p2.split_whitespace().map(String::from).collect();
    let p1v: Vec<String> = p1.split_whitespace().map(String::from).collect();
    let all: Vec<String> = p2v.iter().chain(p1v.iter()).cloned().collect();
    let ilines: Vec<&str> = pml.iter().map(|s| s.as_str()).collect();
    let mut err = String::new();
    if !balance_ok(&pgl) { err.push_str("BAL graphic - -\n"); }
    if !balance_ok(&pml) { err.push_str("BAL gman - -\n"); }
    if !pgfull.contains("2099010101") { err.push_str("VER graphic - -\n"); }
    if !pmfull.contains("2099010101") { err.push_str("VER gman - -\n"); }
    for (tag, orig, prod, pl, k2, k1) in [
        ("graphic", ogfull.as_str(), pgfull.as_str(), &pgl, k2g, k1g),
        ("gman", omfull.as_str(), pmfull.as_str(), &pml, k2m, k1m),
    ] {
        let slots2 = slots_lines(pl, tag, "2.0", k2, &p2v);
        let slots1 = slots_lines(pl, tag, "1.0", k1, &p1v);
        let mut sm: HashMap<String, String> = HashMap::new();
        for (p, m) in slots2.into_iter().chain(slots1.into_iter()) { sm.insert(p, m); }
        let mut im: HashMap<String, usize> = HashMap::new();
        if tag == "gman" { for (p, n) in in20_lines(&ilines, &p1v) { im.insert(p, n); } }
        for p in &all {
            let o = count_occurrences(orig, p);
            let n = count_occurrences(prod, p);
            if n < o { err.push_str(&format!("SLOT {} {} {} {}\n", tag, p, o, n)); }
            if !p1v.contains(p) {
                let miss = sm.get(p).map(|x| x.as_str()).unwrap_or("-");
                if miss != "OK" && miss != "-" { err.push_str(&format!("MISS {} {} {}\n", tag, p, miss)); }
            }
            if tag == "gman" && p1v.contains(p) {
                let iv = *im.get(p).unwrap_or(&0);
                if iv != 0 { err.push_str(&format!("IN20 {} {} {}\n", tag, p, iv)); }
            }
        }
    }
    let mut out = err;
    out.push_str("AUDIT_DONE\n");
    out
}

fn main() {
    let a: Vec<String> = env::args().collect();
    if a.len() < 2 { std::process::exit(2); }
    let mut o = io::BufWriter::new(io::stdout().lock());
    match a[1].as_str() {
        "counts" if a.len() >= 5 => {
            let x = fs::read_to_string(&a[2]).unwrap_or_default();
            let y = fs::read_to_string(&a[3]).unwrap_or_default();
            for p in &a[4..] {
                let _ = writeln!(o, "{} {} {}", p, count_occurrences(&x, p), count_occurrences(&y, p));
            }
        }
        "slots" if a.len() >= 7 => {
            let ls: Vec<String> = fs::read_to_string(&a[2]).unwrap_or_default().split('\n').map(|s| s.trim_end_matches('\r').to_string()).collect();
            for (p, m) in slots_lines(&ls, &a[3], &a[4], &a[5], &a[6..]) {
                let _ = writeln!(o, "{}\t{}", p, m);
            }
        }
        "in20" if a.len() >= 4 => {
            let t = fs::read_to_string(&a[2]).unwrap_or_default();
            let ls: Vec<&str> = t.split('\n').collect();
            for (p, n) in in20_lines(&ls, &a[3..]) { let _ = writeln!(o, "{} {}", p, n); }
        }
        "audit" if a.len() >= 12 => {
            let _ = write!(o, "{}", audit(&a[2], &a[3], &a[4], &a[5], &a[6], &a[7], &a[8], &a[9], &a[10], &a[11]));
        }
        "detect" if a.len() >= 5 => {
            let g: Vec<String> = fs::read_to_string(&a[2]).unwrap_or_default().split('\n').map(|s| s.trim_end_matches('\r').to_string()).collect();
            let m: Vec<String> = fs::read_to_string(&a[3]).unwrap_or_default().split('\n').map(|s| s.trim_end_matches('\r').to_string()).collect();
            for (p, c, d) in detect_lines(&g, &m, &a[4..]) { let _ = writeln!(o, "{} {} {}", p, c, d); }
        }
        _ => { eprintln!("usage: comb-scan counts|slots|in20 ..."); std::process::exit(2); }
    }
}
