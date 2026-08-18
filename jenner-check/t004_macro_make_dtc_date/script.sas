/* Caller for the %make_dtc_date macro from Program/make_dtc_date.sas
   (TrialSAS/Learning-Implementing-cdisc-using-SAS-). The macro definition
   below is byte-identical to the source file (the repo ships no caller for
   it, only the macro itself plus a comment showing the intended output
   format "2000-02-02T05:30:09"); this bundle exercises it against a small
   mock visit-date dataset shaped like the DM/LB domains that call it in
   DM.sas / LB.sas (rfxstdtc/rfxendtc, brthdtc, lbdtc, all built with
   %make_dtc_date-style partial-precision ISO 8601 dates). */
%macro make_dtc_date(dtcdate=,year=.,month=.,day=.,
					hour=.,minute=.,second=.);
	if (&second ne .) then
	/*second不为空，含有秒。则处理*/
		&dtcdate = put(&year,z4.)||"-"||put(&month,z2.)||"-"
			||put(&day,z2.)||"T"||put(&hour,z2.)||":"
			||put(&minute,z2.)||":"||put(&second,z2.);
	else if (&minute ne .) then
		&dtcdate=put(&year,z4.)||"-"||put(&month,z2.)||"-"
			||put(&day,z2.)||"T"||put(&hour,z2.)||":"
			||put(&minute,z2.);
	else if (&hour ne .) then
		&dtcdate=put(&year,z4.)||"-"||put(&month,z2.)||"-"
			||put(&day,z2.)||"T"||put(&hour,z2.);
	else if (&day ne .) then
		&dtcdate=put(&year,z4.)||"-"||put(&month,z2.)||"-"
			||put(&day,z2.);
	else if (&month ne .) then
		&dtcdate=put(&year,z4.)||"-"||put(&month,z2.);
	else if (&year ne .) then
		&dtcdate=put(&year,z4.);
	else if (&year = .) then
		&dtcdate="";
%mend make_dtc_date;

/* Mock visit-date input, shaped like the partial dates DM.sas/LB.sas feed
   this macro (full date, date+time, date only, and a fully missing date). */
data visit_dates;
	length subject $3;
	input subject $ yy mm dd hh mi ss;
	datalines;
101 2010 04 02 09 30 15
102 2010 02 13 .  .  .
103 2010 05  .  .  .  .
104    .  .  .  .  .  .
;
run;

data dm_dates;
	set visit_dates;
	%make_dtc_date(dtcdate=rfxstdtc, year=yy, month=mm, day=dd, hour=hh, minute=mi, second=ss)
run;

proc print data=dm_dates label;
	var subject rfxstdtc;
	title "make_dtc_date: RFXSTDTC built at varying precision (from make_dtc_date.sas)";
run;
