"""SIMH guest probes. Every success is checked against an independent DXR."""
def probe(name, cmd, status=0, extra=""):
    print(f"probe {name}\ncommand {cmd}; ECHO STATUS:$?\nline ^STATUS:{status}$")
    if extra: print(extra)
    print("end")
def assembly(name, expected="DEPTH", status=0):
    probe("assemble-"+name, f"/CONFIG/ASOVL -A -T /WORK/{name} -O /WORK/{name}.DXR /CONFIG/{name}.A",status)
    if status==0:
        probe("compare-"+name, f"/CONFIG/CMPWORDS /WORK/{name}.DXR /CONFIG/{expected}.DXR")
probe("parallel", "/CONFIG/PARALLEL")
for n in (1,2):
    probe("parallel-compare-"+str(n), f"/CONFIG/CMPWORDS /WORK/PAR{n}.DXR /CONFIG/PARALLEL.DXR")
probe("parallel-clean", "LS /SCRATCH", extra="not_matches D[0-7]{6}[YTPROM]")
for n in ("BADOP","BADREF"):
    assembly(n,status=1)
    probe("cleanup-"+n,"LS /WORK/"+n,extra="not_matches D[0-7]{6}[YTPROM]")
for kind in ("COND","MAC","REP","INC"):
    for depth in (1,4,8):
        assembly(kind+str(depth))
assembly("COND18")
assembly("MIXED")
assembly("ITER8")
assembly("REPMULT","REPMULT")
assembly("RESUME","RESUME")
probe("assemble-RESUM6","/CONFIG/ASOVL -S -T /WORK/RESUM6 -O /WORK/RESUM6.DXR /CONFIG/RESUME.S")
probe("compare-RESUM6","/CONFIG/CMPWORDS /WORK/RESUM6.DXR /CONFIG/RESUME.DXR")
for n in ("COND19","MAC9","REP9","INC9"):
    assembly(n,status=1)
for name in ("BADOP","BADREF","MAC8","INC8","REP8","MIXED","ITER8","REPMULT","RESUME","RESUM6","MAC9","INC9","REP9","COND19"):
    probe("scratch-"+name,"LS /WORK/"+name,extra="not_matches D[0-7]{6}[YTPROM]")
probe("final-clean","LS /SCRATCH",extra="not_matches D[0-7]{6}[YTPROM]")
