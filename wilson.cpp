// Independent A210642 certificate verifier. The optional final argument points
// to the forward verifier's raw per-prime occurrence bits, in input order.
#include <algorithm>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <set>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using u64=uint64_t;

static void require(bool b,const string &why) {
    if(!b) throw runtime_error(why);
}
static bool isprime(int p) {
    if(p<2)return false;
    for(int d=2;d<=p/d;d++) if(p%d==0) return false;
    return true;
}

int main(int argc,char** argv) try {
    require(argc==3 || argc==4,"usage: wilson N list.txt [masks.bin]");
    int N=stoi(argv[1]);
    require(N>=7 && N<=10000000,"limit out of range");
    ifstream source(argv[2]), bits;
    require(bool(source),"prime file missing");
    if(argc==4){
        bits.open(argv[3],ios::binary);
        require(bool(bits),"mask file missing");
    }
    set<int> P;
    vector<uint16_t> counts(N+1);
    vector<int> last(N+1);
    u64 comparisons=0;
    int p;
    while(source>>p){
        require(p>2 && p<2*N && isprime(p) && P.insert(p).second,"bad odd prime");
        int m=(p-1)/2, hi=min(N,p-1);
        vector<uint32_t> f(m+1);
        f[0]=1;
        for(int j=1;j<=m;j++) f[j]=u64(j)*f[j-1]%p;
        // Wilson: (p-1-j)! * j! = (-1)^(j+1) mod p.
        // Store *inverse* residues for all positive indices through m.
        vector<uint8_t> seen(p);
        u64 z=(m%2 ? f[m] : p-f[m]);
        for(int j=m;j>=1;j--){
            seen[z]=1;
            z=(z*j)%p;
        }
        require(z==1,"midpoint identity failed");
        vector<unsigned char> reference((hi-m+7)/8);
        if(argc==4) {
            bits.read(reinterpret_cast<char*>(reference.data()),reference.size());
            require(bool(bits),"truncated reference masks");
        }
        for(int i=m-1;i>=p-1-hi;--i){
            int n=p-1-i;
            uint32_t inv=i%2 ? f[i] : p-f[i];
            bool ok=n>=7 && seen[inv]==0;
            if(argc==4){
                int j=m-1-i;
                if(ok!=bool(reference[j/8]&(1u<<(j%8))))
                    throw runtime_error("bit mismatch at p="+to_string(p)+",n="+to_string(n));
                ++comparisons;
            }
            if(ok){
                require(counts[n]<65535,"counter overflow");
                ++counts[n];
                last[n]=p;
            }
            seen[inv]=1;
        }
    }
    require(source.eof(),"invalid input suffix");
    if(argc==4) require(bits.peek()==EOF,"extra mask bytes");
    int missing=0,unique=0;
    set<int> essential;
    for(int n=7;n<=N;++n){
        if(!counts[n]){if(missing<5)cerr<<"no witness: "<<n<<"\n"; ++missing;}
        if(counts[n]==1){++unique;essential.insert(last[n]);}
    }
    cout<<"wilson N="<<N<<" primes="<<P.size()<<" covered="<<N-6-missing
        <<" missing="<<missing<<" unique="<<unique<<" essential="<<essential.size()
        <<" exact_bit_comparisons="<<comparisons<<"\n";
    require(!missing,"coverage incomplete");
    return 0;
} catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
