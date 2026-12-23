// Random shapes (whole numbers, grid shapes with shared sides, wild curves) through native/vector_bool.h,
// compared with what points inside them say. Build + run:
//   g++ -O2 -Wall -Wextra -o /tmp/bf DEV/vector/bool-fuzz.cpp && /tmp/bf 300 [first seed]
#include "../../native/vector_bool.h"
#include <random>
#include <cstdio>
#include <chrono>
using namespace std;
static vector<vector<vbool::P>> flat(const string &d){ vector<vbool::Src> s; vbool::parse(d.data(),d.size(),0,true,s,0); vector<vector<vbool::P>> o; int sub=-1; for(auto&q:s){ if(q.sub!=sub){o.push_back({q.c.a});sub=q.sub;} int n=q.c.line?1:200; for(int i=1;i<=n;i++)o.back().push_back(vbool::at(q.c,i/(double)n)); } return o;}
static int wind(const vector<vector<vbool::P>>&v, vbool::P p,double&nr){ int w=0; for(auto&c:v) for(size_t i=0;i<c.size();i++){ auto a=c[i],b=c[(i+1)%c.size()]; double dx=b.x-a.x,dy=b.y-a.y,l=dx*dx+dy*dy,t=l>0?min(1.,max(0.,((p.x-a.x)*dx+(p.y-a.y)*dy)/l)):0; nr=min(nr,hypot(a.x+t*dx-p.x,a.y+t*dy-p.y)); if((a.y<=p.y)!=(b.y<=p.y)){ double x=a.x+(p.y-a.y)/(b.y-a.y)*(b.x-a.x); if(x>p.x) w+=b.y>a.y?1:-1; } } return w;}
int main(int c,char**v){ int seeds=atoi(v[1]); int bad=0,tests=0; size_t nodes=0; double tm=0; int from=c>2?atoi(v[2]):0;
 for(int sd=from;sd<from+seeds;sd++){ mt19937 r(sd); int mode=sd%6; auto R=[&](int n){return (int)(r()%n);};
  auto coord=[&]{ return mode==0?(double)R(12)*8: mode==1?R(100)+.5: mode==5?R(5)*16.: (r()%100000)/1000.;};
  auto mk=[&](){ string d; int subs=1+R(2); for(int q=0;q<subs;q++){ char b[200]; double x=coord(),y=coord(); 
     if(mode==5||(mode==0&&R(2))){ double w=8+R(4)*8,h=8+R(4)*8; if(R(2)) { double k=.5522847498*w/2,l=.5522847498*h/2,cx=x+w/2,cy=y+h/2,rx=w/2,ry=h/2; snprintf(b,200,"M%g %gC%g %g %g %g %g %gC%g %g %g %g %g %g",cx+rx,cy,cx+rx,cy+l,cx+k,cy+ry,cx,cy+ry,cx-k,cy+ry,cx-rx,cy+l,cx-rx,cy); d+=b; snprintf(b,200,"C%g %g %g %g %g %gC%g %g %g %g %g %gZ",cx-rx,cy-l,cx-k,cy-ry,cx,cy-ry,cx+k,cy-ry,cx+rx,cy-l,cx+rx,cy); d+=b; } else { snprintf(b,200,"M%g %gL%g %gL%g %gL%g %gZ",x,y,x+w,y,x+w,y+h,x,y+h); d+=b;} continue; }
     snprintf(b,200,"M%g %g",x,y); d+=b; int n=2+R(5); for(int i=0;i<n;i++) if(R(2)||mode==4){ snprintf(b,200,"C%g %g %g %g %g %g",coord(),coord(),coord(),coord(),coord(),coord()); d+=b; } else { snprintf(b,200,"L%g %g",coord(),coord()); d+=b; } d+="Z"; } return d; };
  string A=mk(),B=R(8)==0?A:mk(); int ea=R(2),eb=R(2); auto fa=flat(A),fb=flat(B);
  for(int op=0;op<=4;op++){ vb_shape(0,A.data(),A.size(),ea); vb_shape(1,B.data(),B.size(),eb); auto t0=chrono::steady_clock::now(); int n=vb_do(op,0); tm+=chrono::duration<double>(chrono::steady_clock::now()-t0).count(); string o(n,0); if(n)vb_text(&o[0]); auto fo=flat(o); tests++; nodes+=count(o.begin(),o.end(),'C')+count(o.begin(),o.end(),'L');
   int wrong=0,cnt=0; mt19937 q(1); for(int k=0;k<600;k++){ vbool::P p={q()%110000/1000.-3+.0003,q()%110000/1000.-3+.0007}; double nr=1e9; int a=wind(fa,p,nr),b=wind(fb,p,nr); double nz=1e9; int z=wind(fo,p,nz); if(nr<.03) continue; bool ia=ea?a&1:a!=0, ib=eb?b&1:b!=0, w=op==0?ia:op==1?ia||ib:op==2?ia&&!ib:op==3?ia&&ib:ia!=ib; cnt++; if((z!=0)!=w|| (z!=0&&z!=1)) wrong++; }
   if(wrong){ bad++; if(bad<6) printf("seed %d mode %d op %d ea %d eb %d wrong %d/%d\n A %s\n B %s\n = %s\n",sd,mode,op,ea,eb,wrong,cnt,A.c_str(),B.c_str(),o.c_str()); } } }
 printf("%d tests, %d bad, %.1f nodes avg, %.2f ms each\n",tests,bad,nodes/(double)tests,tm*1000/tests); return bad != 0; }
