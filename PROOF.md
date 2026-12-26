# From a prime list to a finite theorem

For $n\ge1$, call $m>1$ a separator if the class of $n!$ modulo $m$ occurs for the first time at $n$ in the list $1!,2!,\ldots,n!$. Write $a(n)$ for the least separator. Large enough moduli separate these integers, so the minimum exists.

**Claim for the supplied lists.** For $7\le n\le10^7$, there exists a prime $p$ in the 213-prime list with $n<p<2n$ that separates $n$. Consequently $a(n)$ is prime and $a(n)<2n$ on that interval. The existence statement is the finite computation. The implication follows from the next lemma.

## 1. Why one witness suffices

**Lemma.** If $n\ge7$ and $m<2n$ is composite, then $m\mid (n-1)!$.

Write $m=ab$ with $2\le a\le b$. Since $2b\le ab<2n$, both factors are at most $n-1$. If $a<b$, they occupy different places in the product $(n-1)!$. If $a=b$ and $a\ge4$, then $4a\le a^2<2n$, so $2a<n$. For $a=2,3$ the same strict inequality follows from $n\ge7$. The distinct factors $a$ and $2a$ occur in $(n-1)!$, and their product is divisible by $a^2$.

Every such $m$ makes both $(n-1)!$ and $n!$ zero modulo $m$. A separating witness below $2n$ forces the least separator to lie below $2n$ as well, so the lemma forces it to be prime. Witnesses need not be minimal. In particular, when $n$ is prime, $n$ itself is a separator even though the search uses only primes larger than $n$.

For $1\le n\le6$, try each $2\le m\le 2n$ in increasing order. The first successes are $2,2,3,4,5,9$. See `small_values` in [replay.py](replay.py) and [small_exact](lean/Small.lean).

## 2. Forward computation

For each listed prime $p$, let $m=(p-1)/2$ and $b=\min(N,p-1)$. The candidates form the interval $m+1\le n\le b$, subject to $n\ge7$. In particular, the checks use the strict inequalities $n<p<2n$.

Start with $r=1$ and an empty set of residues. For $n=1,\dots,b$, replace $r$ by $nr\bmod p$. Before inserting this residue, record a witness if $n\ge7$, $p<2n$ and $r$ is absent. Then insert $r$, even when the index was ineligible. Induction gives $r=n!\bmod p$ at comparison time, with the set containing exactly the classes of $1!,\dots,(n-1)!$. The initial $0!$ is excluded.

[extend.cpp](extend.cpp) validates primes with a sieve and rejects duplicate entries. It records a packed bit for each candidate and counts witnesses by index. A missing index causes the program to fail.

## 3. Independent check by Wilson reflection

For $0\le i\le p-1$, Wilson's theorem and reversal of the last $i$ factors give

$$
-1\equiv(p-1)!\equiv(p-1-i)!\,(-1)^i i!\pmod p.
$$

Thus the inverse of $(p-1-i)!$ is $(-1)^{i+1}i!$ modulo $p$. All factorials used here have index below $p$ and are units. Equality of two residues is equivalent to equality of their inverses.

[wilson.cpp](wilson.cpp) checks primality by trial division. It computes factorials only through $m!$. At the midpoint $(m!)^{-1}\equiv(-1)^{m+1}m!$. Starting there, the recursion

$$
((j-1)!)^{-1}\equiv j(j!)^{-1}\pmod p
$$

marks the inverses corresponding to $m!,\ldots,1!$. It stops before marking $0!$. Next let $i$ decrease from $m-1$ to $p-1-b$. This visits $n=p-1-i$ in increasing order. The inverse from Wilson's formula is tested before insertion. The program accumulates a second coverage count and, when given the forward bit file, compares every candidate bit including failures.

## 4. Certificate acceptance

For each $N$ the input is a list of distinct primes below $2N$. Both checks must give a positive witness count at every index $7\le n\le N$. In the largest run, the total number of comparisons is

$$
\sum_{p\text{ listed}}\bigl(\min(N,p-1)-(p-1)/2\bigr)=186{,}996{,}339.
$$

Each candidate bit is a decision about a pair $(p,n)$. The number of covered indices is $10{,}000{,}000-6=9{,}999{,}994$. A bit is counted in the comparison total whether it is zero or one.

All moduli are below $20{,}000{,}000$. Residue products are less than $4\cdot10^{14}$ and are evaluated with unsigned 64-bit arithmetic. A per-prime sum of indices is at most $N(N+1)/2$, which also fits. There are at most 213 witness contributions per index for the released inputs. The Wilson checker separately guards its 16-bit counter.

The lists alone suffice for checking. No assumption about the search heuristic or randomness enters the implication from the lists to the finite result. See [how to reproduce the run](REPRODUCE.md).
