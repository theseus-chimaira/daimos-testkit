
        .text
        .globl dsh_job_set_state
        .globl dsh_job_set_status
        .globl dsh_job_set_tty
dsh_job_set_state:
        dpb 2,[POINT 2,3(1),27]
        popj 17,
dsh_job_set_status:
        dpb 2,[POINT 8,3(1),35]
        popj 17,
dsh_job_set_tty:
        dpb 2,[POINT 4,3(1),25]
        popj 17,
