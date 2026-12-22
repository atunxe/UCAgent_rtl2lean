#include "Vmonitor.h"
#include <cstdio>
int main(int argc,char**argv){
  Verilated::commandArgs(argc,argv);
  Vmonitor m;
  while(fread(m.drive.data(),sizeof(m.drive),1,stdin)==1){
    m.clock=0; m.eval();
    fwrite(m.sample.data(),sizeof(m.sample),1,stdout); fflush(stdout);
    m.clock=1; m.eval(); m.clock=0; m.eval();
  }
  m.final();
}
