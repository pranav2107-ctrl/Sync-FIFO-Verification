#!/usr/bin/perl
# PERL regression script: compile -> simulate -> parse log -> report
# Run from the repository root:  perl scripts/run_fifo.pl
# Author: Bapanapalle Pranav (24BVD0210)
use strict;
use warnings;

# Configuration
my $num_runs    = 3;
my $design_file = "rtl/sync_fifo.v";
my $tb_file     = "tb/tb_fifo.sv";
my $top_module  = "tb_fifo";
my $log_file    = "transcript.log";

my ($passed, $failed) = (0, 0);

print "===== FIFO REGRESSION TEST START =====\n\n";

for my $run (1 .. $num_runs) {
    print "Running Simulation $run ...\n";

    # Step 1: compile RTL and testbench using vlog
    my $compile_cmd = "vlog $design_file $tb_file > $log_file 2>&1";
    system($compile_cmd);

    # Step 2: run simulation in batch mode using vsim
    my $sim_cmd = "vsim -batch -do \"run -all; quit\" $top_module >> $log_file 2>&1";
    system($sim_cmd);

    # Step 3: parse log for error messages
    open(my $fh, '<', $log_file) or die "Cannot open log: $!";
    my $found_error = 0;
    while (my $line = <$fh>) {
        if ($line =~ /\bERROR:/i) {
            $found_error = 1;
            last;
        }
    }
    close($fh);

    # Step 4: report result
    if ($found_error) {
        print "Run $run : FAIL\n\n";
        $failed++;
    } else {
        print "Run $run : PASS\n\n";
        $passed++;
    }
}

print "Summary: $passed passed, $failed failed out of $num_runs runs\n";
print "===== FIFO REGRESSION TEST END =====\n";
