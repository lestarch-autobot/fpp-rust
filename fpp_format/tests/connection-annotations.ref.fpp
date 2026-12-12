topology T {
    instance a
    instance b
    connections C {
        @ Pre
        a.p -> b.p  @< Post
        @ Pre 1
        @ Pre 2
        unmatched a.p[0] -> b.p[1]  @< Post 1
                                    @< Post 2
        a.q -> b.q
        @ Pre after a comma
        b.q -> a.q # A comment
        a.q -> a.q  @< A no-break space at the end is of the annotation 
        @ A no-break space at the end, and blanks after it 
        @ 　
        @ Pre of the last connection
        b.p -> a.p  @< Post of the last connection
    }
}
