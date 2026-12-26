// A210642. Expand a small prime cover, or check an existing list.
// Positive subscripts only. All residues are computed with unsigned 64-bit products.
#include <algorithm>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <numeric>
#include <set>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using u64=uint64_t;

struct Stats {
    int p, covered=0;
    u64 sum=0;
};

int main(int argc,char** argv) try {
    if(argc!=5 && argc!=6) throw runtime_error("usage: extend generate|verify N list.txt rows.csv [masks.bin]");
    string mode=argv[1];
    if(mode!="generate" && mode!="verify") throw runtime_error("unknown mode");
    int N=stoi(argv[2]);
    if(N<7 || N>10000000) throw runtime_error("7 <= N <= 10000000");
    ifstream source(argv[3]);
    if(!source) throw runtime_error("missing input");
    ofstream bits;
    if(argc==6){
        bits.open(argv[5],ios::binary);
        if(!bits) throw runtime_error("cannot write masks");
    }
    vector<bool> composite(2*N);
    for(int i=2;i*i<2*N;i++) if(!composite[i])
        for(int j=i*i;j<2*N;j+=i) composite[j]=true;
    vector<int> freq(N+1,0), last(N+1,0);
    vector<Stats> rows;
    set<int> used;
    u64 steps=0;
    int missing=N-6;
    auto process = [&](int p) {
        if(p<2||p>=2*N||composite[p]||!used.insert(p).second)
            throw runtime_error("invalid/duplicate prime "+to_string(p));
        const int stop=min(N,p-1);
        const int begin=p/2+1;
        vector<unsigned char> mask((stop-begin+8)/8);
        vector<u64> seen((p+63)/64);
        u64 r=1;
        Stats row{p};
        for(int n=1;n<=stop;n++){
            r=r*n%p;
            auto &word=seen[r>>6];
            u64 bit=u64(1)<<(r&63);
            if(n>=7 && p<2*n && !(word&bit)){
                if(!freq[n]++) --missing;
                last[n]=p;
                row.covered++;
                row.sum+=n;
                mask[(n-begin)/8] |= 1u<<((n-begin)%8);
            }
            word|=bit;
        }
        rows.push_back(row);
        if(argc==6 && !mask.empty()) bits.write(reinterpret_cast<const char*>(mask.data()),mask.size());
        steps+=stop;
    };
    int p;
    while(source>>p) process(p);
    if(!source.eof()) throw runtime_error("bad prime list");
    if(mode=="generate"){
        // A fixed, reproducible trial order. Misses still cover other indices.
        int first=7;
        while(missing){
            while(first<=N && freq[first]) ++first;
            if(first>N) throw runtime_error("bad counter");
            int start=min(2*first-1,max(first+1,int((u64(first)*197)/100)));
            int q=start;
            while(q>first && (composite[q]||used.count(q))) --q;
            if(q==first){
                q=2*first-1;
                while(q>start && (composite[q]||used.count(q))) --q;
                if(q==start) throw runtime_error("uncovered n="+to_string(first));
            }
            process(q);
            if(rows.size()%50==0)
                cerr<<"selected="<<rows.size()<<" first="<<first<<" remaining="<<missing<<"\n";
        }
    }
    if(missing) throw runtime_error("missing indices: "+to_string(missing));
    set<int> essential;
    int unique=0, peak=0;
    for(int n=7;n<=N;++n){
        if(freq[n]==1){ ++unique; essential.insert(last[n]); }
        peak=max(peak,freq[n]);
    }
    sort(rows.begin(),rows.end(),[](const Stats& a,const Stats& b){return a.p<b.p;});
    ofstream csv(argv[4]);
    csv<<"p,count,sum_indices,essential\n";
    for(auto row:rows) {
        csv<<row.p<<','<<row.covered<<','<<row.sum<<','<<essential.count(row.p)<<'\n';
        if(mode=="generate") cout<<row.p<<'\n';
    }
    csv.close();
    if(!csv)throw runtime_error("failed to save rows");
    if(argc==6){bits.close(); if(!bits)throw runtime_error("failed to save masks");}
    cerr<<"forward N="<<N<<" primes="<<rows.size()<<" steps="<<steps<<" covered="<<N-6
        <<" missing="<<missing<<" unique="<<unique<<" essential="<<essential.size()
        <<" max_multiplicity="<<peak<<"\n";
    return 0;
} catch(const exception& e){cerr<<e.what()<<"\n";return 1;}
