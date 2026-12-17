# module Jive

"""
    sprint_plain(x)::String

get `Base.show` text/plain output of the `x`
"""
function sprint_plain(x)::String
    sprint(io -> show(io, MIME"text/plain"(), x))
end

"""
    sprint_colored(x)::String

get `Base.show` text/plain output of the `x` with color
"""
function sprint_colored(x)::String
    sprint(io -> show(io, MIME"text/plain"(), x); context = :color => true)
end

"""
    sprint_html(x)::String

get `Base.show` text/html output of the `x`
"""
function sprint_html(x)::String
    sprint(io -> show(io, MIME"text/html"(), x))
end


# compat julia 1.5
if VERSION < v"1.6"
function Base.redirect_stdout(ioc::IOContext)
    Base.redirect_stdout(ioc.io)
end
end # if

macro sprint_plain(ex)
    if ex isa Expr && ex.head === :call
        quot = quote
            fname = tempname()
            old_stdout = Base.stdout
            open(fname, "w") do fout
                ioc = IOContext(fout, :color => false)
                redirect_stdout(ioc) do
                    $ex
                end
            end
            redirect_stdout(old_stdout)
            output = read(fname, String)
            return output::String
        end
        esc(quot)
    else
        quot = quote
            sprint_plain($ex)
        end
        esc(quot)
    end
end

macro sprint_colored(ex)
    if ex isa Expr && ex.head === :call
        quot = quote
            fname = tempname()
            old_stdout = Base.stdout
            open(fname, "w") do fout
                ioc = IOContext(fout, :color => true)
                redirect_stdout(ioc) do
                    $ex
                end
            end
            redirect_stdout(old_stdout)
            output = read(fname, String)
            return output::String
        end
        esc(quot)
    else
        quot = quote
            sprint_colored($ex)
        end
        esc(quot)
    end
end

# module Jive
