// Search for root-pair consequences of the polarized Jordan identity.
// Input is the integer anticommutator table made by tables.py.
#include <algorithm>
#include <array>
#include <iostream>
#include <vector>
#include <map>
#include <cstdlib>
using namespace std;
struct Term {int i,c;};
using Vec=vector<Term>;
int main(){
 int m; if(!(cin>>m)) return 1;
 vector<Vec> table(m*m);
 vector<bool> known(m*m);
 auto pairid=[&](int a,int b){return min(a,b)*m+max(a,b);};
 for(int a=0;a<m;a++)for(int b=a;b<m;b++){
  int p=pairid(a,b),k,n;cin>>k>>n;known[p]=k;
  for(int j=0;j<n;j++){int i,c;cin>>i>>c;table[p].push_back({i,c});}
 }
 // Compute each triple if all inner multiplications are known. Dependence
 // on a previous newly established pair is handled on the next sweep.
 for(int pass=0;;pass++){
  vector<char> ok(m*m*m);
  vector<Vec> tri(m*m*m);
  for(int a=0;a<m;a++)for(int b=a;b<m;b++)for(int c=0;c<m;c++){
   int p=pairid(a,b),t=p*m+c; if(!known[p])continue;
   ok[t]=1;
   for(auto [i,u]:table[p]){
    int h=pairid(i,c);if(!known[h]){ok[t]=0;break;}
    for(auto [j,v]:table[h])tri[t].push_back({j,u*v});
   }
  }
  int gained=0;
  for(int a=0;a<m;a++)for(int b=a;b<m;b++)for(int c=b;c<m;c++)for(int v=0;v<m;v++){
   int sep[3]={a,b,c}, ps[3]={pairid(b,c),pairid(c,a),pairid(a,b)};
   bool good=true;
   for(int k=0;k<3;k++)if(!ok[ps[k]*m+v]||!known[pairid(sep[k],v)]){good=false;break;}
   if(!good)continue;
   // sum (sep * ((bc)*v) - (bc)*(sep*v))
   array<int,36> ids{}, coeff{};int used=0;
   auto add=[&](int i,int j,int h){
    int p=pairid(i,j);if(known[p])return;
    int k=0;while(k<used&&ids[k]!=p)k++;
    if(k==used){if(used==36)abort();ids[used++]=p;}coeff[k]+=h;
   };
   for(int k=0;k<3;k++){
    for(auto [j,h]:tri[ps[k]*m+v])add(sep[k],j,h);
    for(auto [j,h]:table[ps[k]])for(auto [i,t]:table[pairid(sep[k],v)]) add(j,i,-h*t);
   }
   int count=0,target=-1;
   for(int k=0;k<used;k++)if(coeff[k]){count++;target=ids[k];}
   if(count==1){
    cout<<target/m<<" "<<target%m<<" "<<a<<" "<<b<<" "<<c<<" "<<v<<"\n";
    known[target]=true;gained++;
   }
  }
  if(!gained)break;
 }
 int left=0;for(int a=0;a<m;a++)for(int b=a;b<m;b++)if(!known[pairid(a,b)]){
  if(left<12)cerr<<" ("<<a<<","<<b<<")";left++;}
 cerr<<" remaining="<<left<<"\n";return left!=0;
}
