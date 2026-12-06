#!/bin/sh
# Additional probes for the existing native overlay guest runner.
# The same shell instance deliberately retains exported variables.
cat <<'PROBES'
probe scratch-option
command /CONFIG/ASOVL -A -T /WORK -O /WORK/OPTION.DXR /CONFIG/SIMPLE.A; ECHO STATUS:$?
contains STATUS:0
end
probe scratch-option-compare
command /CONFIG/CMPWORDS /WORK/OPTION.DXR /CONFIG/SIMPLE.DXR; ECHO STATUS:$?
contains STATUS:0
end
probe scratch-environment
command EXPORT DAS_SCRATCH=/WORK; /CONFIG/ASOVL -A -O /WORK/ENV.DXR /CONFIG/SIMPLE.A; ECHO STATUS:$?
contains STATUS:0
end
probe scratch-environment-compare
command /CONFIG/CMPWORDS /WORK/ENV.DXR /CONFIG/SIMPLE.DXR; ECHO STATUS:$?
contains STATUS:0
end
probe scratch-precedence
command EXPORT DAS_SCRATCH=/MISSING; /CONFIG/ASOVL -A -T /SCRATCH -O /WORK/OVERRIDE.DXR /CONFIG/SIMPLE.A; ECHO STATUS:$?
contains STATUS:0
end
probe scratch-precedence-compare
command /CONFIG/CMPWORDS /WORK/OVERRIDE.DXR /CONFIG/SIMPLE.DXR; ECHO STATUS:$?
contains STATUS:0
end
probe scratch-invalid-env
command /CONFIG/ASOVL -A -O /WORK/BAD.DXR /CONFIG/SIMPLE.A; ECHO STATUS:$?
contains STATUS:1
contains DAS SCRATCH ERROR
end
probe scratch-file-not-dir
command /CONFIG/ASOVL -A -T /CONFIG/SIMPLE.A -O /WORK/BAD.DXR /CONFIG/SIMPLE.A; ECHO STATUS:$?
contains STATUS:1
contains DAS SCRATCH ERROR
end
probe scratch-empty
command /CONFIG/ASOVL -A -T "" -O /WORK/BAD.DXR /CONFIG/SIMPLE.A; ECHO STATUS:$?
contains STATUS:1
end
probe scratch-clean
command LS /SCRATCH; ECHO STATUS:$?
contains STATUS:0
not_contains D000005
end
probe scratch-work-clean
command LS /WORK; ECHO STATUS:$?
contains STATUS:0
not_contains D000005
end
PROBES
