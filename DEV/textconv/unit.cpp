// DEV/textconv/unit.cpp - the picture -> text art matchers (native/textconv.h, R4-49; ANSI / ASCII
// shape matcher 2026-12-08) without DRAW:
//   g++ -std=c++17 -O2 -Inative -o /tmp/tc-unit DEV/textconv/unit.cpp && /tmp/tc-unit
// ANSI: a flat colour = a full block, a top / bottom split = a half block, see-through = clear,
// a mid grey = a shade with a legal (0-7) background; PETSCII: the screen colour picked and a
// half glyph; ASCII: dark -> light = sparse -> dense glyphs, white ink on black; adjust: kaleidotron's chain.
#include "textconv.h"
#include <cstdio>
static uint32_t EGA[16]={0x000000,0x0000AA,0x00AA00,0x00AAAA,0xAA0000,0xAA00AA,0xAA5500,0xAAAAAA,0x555555,0x5555FF,0x55FF55,0x55FFFF,0xFF5555,0xFF55FF,0xFFFF55,0xFFFFFF};
int fails=0;
#define CHECK(c,msg) do{ if(!(c)){printf("FAIL %s\n",msg);fails++;} else printf("ok   %s\n",msg);}while(0)
int main(){
  const int W=64,H=64; std::vector<uint32_t> img(W*H);
  // 1 solid red -> full block fg 4 (or space bg 4)
  for(auto&p:img)p=0xFFAA0000;
  // an 8x16 font with the block glyphs ANSI uses
  std::vector<uint8_t> F(256*128,0);
  for(int y=0;y<16;y++)for(int x=0;x<8;x++){
    auto at=[&](int c)->uint8_t&{return F[c*128+y*8+x];};
    at(219)=1; at(223)=y<8; at(220)=y>=8; at(221)=x<4; at(222)=x>=4;
    at(176)=(x%2==0&&y%2==0); at(177)=((x+y)%2==0); at(178)=!(x%2==1&&y%2==1);
    at(254)=(y>=4&&y<12&&x>=1&&x<7);
  }
  float prm[23]={0.3f,0.5f,1,0,1,1,1,1,0, .5f,.5f,.5f,.5f,.5f,.5f,.5f,.5f, 1, 1,1,1,1, 0}; std::vector<int32_t> out(8*4);
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data());
  int c=out[0]; CHECK(((c&255)==219&&((c>>8)&255)==4)||((c&255)==32&&((c>>16)&255)==4),"ansi: solid red = red block");
  // 2 top white / bottom black inside each cell row (16px cells) -> half block 223 or 220
  for(int y=0;y<H;y++)for(int x=0;x<W;x++)img[y*W+x]=((y%16)<8)?0xFFFFFFFF:0xFF000000;
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data());
  c=out[5]; CHECK((c&255)==223||(c&255)==220,"ansi: top/bottom split = half block");
  // 3 transparent -> clear bit
  for(auto&p:img)p=0;
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data());
  CHECK(out[3]&(1<<24),"ansi: transparent = clear");
  // 4 50% grey dither between black and white (non-ice) -> a shade or grey
  for(auto&p:img)p=0xFF7F7F7F;
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data());
  c=out[0]; printf("     grey cell: ch %d fg %d bg %d\n",c&255,(c>>8)&255,(c>>16)&255);
  CHECK(((c>>16)&255)<8,"ansi: non-iCE bg in 0-7");
  // 5 the supplements (R4-64 / R4-65): a white square in the middle of each cell on black
  for(int y=0;y<H;y++)for(int x=0;x<W;x++){int cx=x%8,cy=y%16; img[y*W+x]=(cy>=4&&cy<12&&cx>=1&&cx<7)?0xFFFFFFFF:0xFF000000;}
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data());
  CHECK((out[0]&255)==254,"ansi: a centred square = the small square (254) by default");
  prm[17]=0;
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data());
  {bool any=false; for(int v:out) any|=((v&255)==254); CHECK(!any,"ansi: SMALL SQUARE off = no 254 anywhere");}
  prm[17]=1;
  std::vector<uint8_t> al(256,1); al[254]=0;
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,(intptr_t)al.data(),(intptr_t)out.data());
  {bool any=false; for(int v:out) any|=((v&255)==254); CHECK(!any,"ansi: CHARACTERS without 254 = no 254 anywhere");}
  // swap: solid red block -> its colours swapped (fg 0? bg 4) - a red cell stays red to the eye
  for(auto&p:img)p=0xFFAA0000;
  prm[22]=1;
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data());
  prm[22]=0;
  c=out[0]; printf("     swapped red: ch %d fg %d bg %d\n",c&255,(c>>8)&255,(c>>16)&255);
  CHECK(((c&255)==219&&((c>>16)&255)==4)||((c&255)==32&&((c>>8)&255)==4),"ansi: INVERT swaps FG and BG");
  // use: a dark grey the medium shade fits - nothing else fits, so it stays at any USE
  for(auto&p:img)p=0xFF1A1A1A;
  int n0=0,n1=0;
  prm[10]=0; gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data()); for(int v:out) n0+=((v&255)==177);
  prm[10]=1; gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data()); for(int v:out) n1+=((v&255)==177);
  prm[10]=.5f;
  printf("     medium shade cells: use 0 -> %d, use 1 -> %d\n",n0,n1);
  CHECK(n1>=n0&&n1>0,"ansi: USE 1 keeps the medium shade at least as often as USE 0");
  // and on the 2A grey (dark shade by default) a medium USE of 1 wins it over
  for(auto&p:img)p=0xFF2A2A2A;
  n0=0; n1=0;
  gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data()); for(int v:out) n0+=((v&255)==177);
  prm[10]=1; gj_tc_ansi((intptr_t)img.data(),W,H,8,4,8,16,(intptr_t)F.data(),(intptr_t)EGA,16,(intptr_t)prm,0,(intptr_t)out.data()); for(int v:out) n1+=((v&255)==177);
  prm[10]=.5f;
  printf("     2A grey medium cells: use .5 -> %d, use 1 -> %d\n",n0,n1);
  CHECK(n1>n0,"ansi: a medium USE of 1 takes cells from the dark shade");
  // synthetic 8x8 font: 32 space, 160 full, 98 lower half, 226 upper half? use own codes
  std::vector<uint8_t> G(256*64,0);
  for(int i=0;i<64;i++)G[160*64+i]=1;
  for(int i=32;i<64;i++)G[98*64+i]=1;      // lower half
  for(int i=0;i<64;i++)G[65*64+i]=((i%8)+(i/8))%2; // checker, non-block
  // PETSCII: blue bg everywhere with red lower half cells
  for(int y=0;y<H;y++)for(int x=0;x<W;x++)img[y*W+x]=((y%8)>=4)?0xFFAA0000:0xFF0000AA;
  std::vector<int32_t> po(8*8); int32_t bg=-9;
  gj_tc_petscii((intptr_t)img.data(),W,H,8,8,8,8,(intptr_t)G.data(),(intptr_t)EGA,16,1.0f,-1,0,0,(intptr_t)po.data(),(intptr_t)&bg);
  c=po[9]; printf("     petscii bg %d cell ch %d fg %d\n",bg,c&255,(c>>8)&255);
  CHECK((bg==1&&(c&255)==98&&((c>>8)&255)==4)||(bg==4),"petscii: blue bg, red lower half glyph");
  { // use: a glyph's share of the cells, 0 none, 1/2 its own, 1 all, a line between
    const int UW=160,UH=80,N=200; std::vector<uint32_t> im(UW*UH);
    for(int y=0;y<UH;y++)for(int x=0;x<UW;x++){int v=(x*7+y*3+(x*y)%61)&255; im[y*UW+x]=0xFF000000u|(v<<16)|((v*2/3)<<8)|(255-v);}
    uint8_t al[256]={0}; al[98]=al[65]=al[160]=1;
    std::vector<int32_t> o(N); int32_t b2=0; float use[256];
    auto run=[&](bool on){gj_tc_petscii((intptr_t)im.data(),UW,UH,20,10,8,8,(intptr_t)G.data(),(intptr_t)EGA,16,1.0f,-1,(intptr_t)al,on?(intptr_t)use:0,(intptr_t)o.data(),(intptr_t)&b2);};
    auto cnt=[&](int g){int n=0;for(int v:o)n+=(v&255)==g;return n;};
    for(float&u:use)u=.5f;
    run(false); const auto plain=o; const int own=cnt(65);
    run(true); CHECK(o==plain,"use: all at 50% = as without it");
    bool line=true; printf("     use: own %d;",own);
    for(int k=0;k<=10;k++){use[65]=k/10.f; run(true); const int n=cnt(65),w=k<5?own*k/5:own+(N-own)*(k-5)/5; printf(" %d",n); line=line&&std::abs(n-w)<=2;} puts("");
    CHECK(line,"use: 0 none, 50% its own, 100% all, a line between");
    use[65]=1; use[98]=1; use[160]=.5f; run(true); CHECK(cnt(65)+cnt(98)==N&&cnt(65)>0&&cnt(98)>0,"use: two at 100% share the cells");
    for(float&u:use)u=0; run(true); CHECK(o==plain,"use: every one at 0 = as without it");
    CHECK(b2>=0&&cnt(32)==0,"use: only the glyphs allowed");
  }
  // ASCII: gradient black->white across, flags colour off
  std::vector<uint8_t> A(256*64,0);
  for(int k=32;k<127;k++){int n=(k-32)*64/95; for(int i=0;i<n;i++)A[k*64+i]=1;}
  for(int y=0;y<H;y++)for(int x=0;x<W;x++){int v=x*255/(W-1); img[y*W+x]=0xFF000000|(v<<16)|(v<<8)|v;}
  std::vector<int32_t> ao(8*8);
  gj_tc_ascii((intptr_t)img.data(),W,H,8,8,8,8,(intptr_t)A.data(),(intptr_t)EGA,16,0,-1,-1,0,0,0,0,(intptr_t)ao.data());
  printf("     ascii row:"); for(int i=0;i<8;i++)printf(" %d",ao[i]&255); printf(" fg %d bg %d\n",(ao[7]>>8)&255,(ao[7]>>16)&255);
  CHECK((ao[0]&255)<(ao[7]&255)&&((ao[7]>>8)&255)==15&&((ao[7]>>16)&255)==0,"ascii: dark->light = sparse->dense white on black");
  // adjust (kaleidotron's chain): all 0 / gamma 1 = unchanged; saturation -1 = grey, alpha kept;
  // brightness +1 = white; invert 1 = the negative; posterize 2 = black or white
  uint32_t px2[2]={0xFFAA0000u,0x80336699u};
  float adj[11]={0,0,1,0,0,0,0,0,0,0,0};
  gj_tc_adjust((intptr_t)px2,2,1,(intptr_t)adj);
  CHECK(px2[0]==0xFFAA0000u&&px2[1]==0x80336699u,"adjust: neutral leaves the pixels");
  adj[8]=-1; gj_tc_adjust((intptr_t)px2,2,1,(intptr_t)adj); adj[8]=0;
  CHECK(((px2[0]>>16)&255)==((px2[0]>>8)&255)&&((px2[0]>>8)&255)==(px2[0]&255)&&(px2[1]>>24)==0x80,"adjust: saturation -1 = grey, alpha kept");
  uint32_t px3[1]={0xFF102030u}; adj[0]=1; gj_tc_adjust((intptr_t)px3,1,1,(intptr_t)adj); adj[0]=0;
  CHECK(px3[0]==0xFFFFFFFFu,"adjust: brightness +1 = white");
  px3[0]=0xFF102030u; adj[6]=1; gj_tc_adjust((intptr_t)px3,1,1,(intptr_t)adj); adj[6]=0;
  CHECK(px3[0]==0xFFEFDFCFu,"adjust: invert 1 = the negative");
  px3[0]=0xFF10F030u; adj[5]=2; gj_tc_adjust((intptr_t)px3,1,1,(intptr_t)adj); adj[5]=0;
  CHECK(px3[0]==0xFF00FF00u,"adjust: posterize 2 = 0 or 255");
  // render, 9 px cells: char 196 (a line character) repeats its 8th column, 'A' gets BG there
  {
    std::vector<uint8_t> F(256*8*2,0);
    for(int y=0;y<2;y++)for(int x=0;x<8;x++){F[196*16+y*8+x]=1; F[65*16+y*8+x]=1;}
    int32_t cl[2]={196|(15<<8)|(1<<16), 65|(15<<8)|(1<<16)};
    std::vector<uint32_t> d9(18*2,0), d8(16*2,0);
    gj_tc_render((intptr_t)cl,2,1,(intptr_t)F.data(),8,2,(intptr_t)EGA,16,(intptr_t)d9.data(),18,2,1);
    gj_tc_render((intptr_t)cl,2,1,(intptr_t)F.data(),8,2,(intptr_t)EGA,16,(intptr_t)d8.data(),16,2,0);
    CHECK(d9[8]==0xFFFFFFFFu&&d9[17]==0xFF0000AAu&&d9[9]==0xFFFFFFFFu&&d8[8]==0xFFFFFFFFu,"render: 9 px cells - line char joins, 'A' gets BG, the next cell starts at 9");
  }
  printf(fails?"FAILED %d\n":"ALL OK\n",fails); return fails;
}
