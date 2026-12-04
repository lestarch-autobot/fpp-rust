@ CRLF line endings, tabs and odd spacing
passive   component	Crlf {
	@ annotation with trailing spaces   
	sync input port p : [ 1 + 1 ] serial   @< post annotation

	output port o :
	  serial
	;;; sync input port q: serial ; output port r: [3] serial
	match r \
	  with q2
	sync input port q2: [3] serial
}
