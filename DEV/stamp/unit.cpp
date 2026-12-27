// unit test of native/stamp_clip.h: g++ -std=c++17 -fsanitize=address,undefined -Wall -o /tmp/sc DEV/stamp/unit.cpp && /tmp/sc
#include "../../native/stamp_clip.h"
#include <cstdio>
#include <cstring>
int bad=0,n=0; void ck(bool b,const char*t){++n; if(!b){++bad;printf("FAIL %s\n",t);}}
int main(){ const int W=10,H=8; std::vector<uint32_t> p(W*H,0xFF00FF00u),m(6*5,0); intptr_t P=(intptr_t)p.data();
 auto fill=[&](uint32_t c){for(auto&v:p)v=c;};
 // everything, no lock
 gj_stamp_keep(P,W,H,-3,-3,50,50); fill(0xFFFF0000u); gj_stamp_clip(P,W,0,0,0,0,0,0,0,0,0,0,0); ck(p[0]==0xFFFF0000u&&p[79]==0xFFFF0000u,"no selection");
 fill(0xFF00FF00u); gj_stamp_keep(P,W,H,0,0,W,H); fill(0xFFFF0000u); gj_stamp_clip(P,W,-2,-1,1,1,1,3,3,0,0,0,0); int in=0; for(int y=0;y<H;y++)for(int x=0;x<W;x++){bool s=x>=3&&x<=5&&y>=2&&y<=4; in+=s; ck(p[y*W+x]==(s?0xFFFF0000u:0xFF00FF00u),"box with apron");} ck(in==9,"9");
 fill(0xFF00FF00u); m[2*6+2]=0xFFFFFFFFu; m[2*6+3]=0x80FFFFFFu; m[2*6+4]=0xFF000000u; gj_stamp_keep(P,W,H,0,0,W,H); fill(0xFFFF0000u); gj_stamp_clip(P,W,0,0,1,0,0,9,9,(intptr_t)m.data(),6,5,0);
 ck(p[22]==0xFFFF0000u,"mask full"); ck(((p[23]>>16)&255)==128&&((p[23]>>8)&255)==127&&(p[23]>>24)==255,"mask half"); ck(p[24]==0xFF00FF00u,"black = not"); ck(p[79]==0xFF00FF00u,"off the mask");
 fill(0xFF00FF00u); gj_stamp_keep(P,W,H,0,0,W,H); fill(0); gj_stamp_clip(P,W,0,0,1,0,0,9,9,(intptr_t)m.data(),6,5,0); ck(p[22]==0,"erased"); ck((p[23]>>24)==127&&(p[23]&0xFFFFFF)==0x00FF00,"half erased keeps its color");
 fill(0); p[5]=0xFF00FF00u; gj_stamp_keep(P,W,H,0,0,W,H); fill(0xFFFF0000u); gj_stamp_clip(P,W,0,0,0,0,0,0,0,0,0,0,1); ck(p[5]==0xFFFF0000u&&p[4]==0,"locked");
 gj_stamp_keep(P,W,H,20,20,5,5); gj_stamp_clip(P,W,0,0,1,0,0,1,1,0,0,0,0); ck(p[5]==0xFFFF0000u,"off the picture");
 printf("%d checks, %d failed\n",n,bad); return bad; }
