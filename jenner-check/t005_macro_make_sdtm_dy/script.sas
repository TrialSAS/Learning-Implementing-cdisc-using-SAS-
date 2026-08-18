/* Caller for the %make_sdtm_dy macro from Program/make_sdtm_dy.sas
   (TrialSAS/Learning-Implementing-cdisc-using-SAS-), which LB.sas invokes
   as %make_sdtm_dy(date=lbdtc) after merging in RFSTDTC from the DM domain.
   The macro definition below is byte-identical to the source file. This
   bundle reproduces that exact call site against a small mock dataset of
   USUBJID/RFSTDTC/LBDTC pairs shaped like the merged lb/target.dm dataset
   LB.sas builds, covering a lab date before, on, and after the reference
   start date -- the >= branch the macro's DY calculation depends on. */
%macro make_sdtm_dy(refdate=RESTDTC,date=);
	if length(&date)>=10 and length(&refdate)>=10 then
		do;
			if input(substr(%substr("&date",2,%length(&date)-
				3)dtc,1,10),yymmdd10.) >=
				input(substr(%substr("&refdate",2,%length(&refdate)-3)dtc,1,10),yymmdd10.) then
				/*SUBSTR(matrix, position <, length> ); 表示从matrix中从position开始，截取length长度的字段形成新的string。*/

					%upcase(%substr("&date",2,%length(&date)-3))DY =
					input(substr(%substr("&date",2,%length(&date)-3)dtc,1,10),yymmdd10.)-
					input(substr(%substr("&refdate",2,%length(&refdate)-3)dtc,1,10),yymmdd10.)+1;

			else
				%upcase(%substr("&date",2,%length(&date)-3))DY =
				input(substr(%substr("&date",2,%length(&date)-3)dtc,1,10),yymmdd10.)-
				input(substr(%substr("refdate",2,%length(&refdate)-3)dtc,1,10),yymmdd10.);
		end;
%mend make_sdtm_dy;

/* Mock merged lb/target.dm rows: usubjid, rfstdtc (from DM), lbdtc (from LB) */
data lb;
	length usubjid $9 rfstdtc $10 lbdtc $10;
	input usubjid $ rfstdtc $ lbdtc $;
	datalines;
UNI101 2010-04-02 2010-04-01
UNI101 2010-04-02 2010-04-02
UNI101 2010-04-02 2010-07-03
UNI102 2010-02-13 2010-05-10
;
run;

data lb;
	set lb;
	%make_sdtm_dy(refdate=rfstdtc,date=lbdtc)
run;

proc print data=lb label;
	var usubjid rfstdtc lbdtc lbdy;
	title "make_sdtm_dy: LBDY relative to RFSTDTC (from make_sdtm_dy.sas / LB.sas call site)";
run;
