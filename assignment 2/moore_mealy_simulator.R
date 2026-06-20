%%R
`%||%` <- function(a,b) if (is.null(a)) b else a

process_moore <- function(trans, outputs, initial, input_str, symbols){
  st <- initial
  states <- st
  outs <- outputs[[st]] %||% ""
  n <- nchar(input_str)
  for(i in seq_len(n)){
    c <- substr(input_str,i,i)
    if(!(c %in% symbols)) stop(paste("Bad symbol:", c))
    key <- paste(st,c,sep=",")
    nxt <- trans[[key]]
    if(is.null(nxt)) stop(paste("No transition for", key))
    st <- nxt
    states <- c(states, st)
    outs <- c(outs, outputs[[st]] %||% "")
  }
  list(states=states, outputs=outs)
}

process_mealy <- function(trans, initial, input_str, symbols){
  st <- initial
  states <- st
  outs <- character()
  n <- nchar(input_str)
  for(i in seq_len(n)){
    c <- substr(input_str,i,i)
    if(!(c %in% symbols)) stop(paste("Bad symbol:", c))
    key <- paste(st,c,sep=",")
    pair <- trans[[key]]
    if(is.null(pair)) stop(paste("No transition for", key))
    nxt <- pair[1]; o <- pair[2]
    outs <- c(outs, o)
    st <- nxt
    states <- c(states, st)
  }
  list(states=states, outputs=outs)
}

moore_parity_example <- function(){
  symbols <- c('0','1')
  trans <- list('even,0'='even','even,1'='odd','odd,0'='odd','odd,1'='even')
  outputs <- list(even='0', odd='1')
  list(trans=trans, outputs=outputs, initial='even', symbols=symbols)
}

mealy_01_detector <- function(){
  symbols <- c('0','1')
  trans <- list('s0,0'=c('s1','0'),'s0,1'=c('s0','0'),'s1,0'=c('s1','0'),'s1,1'=c('s0','1'))
  list(trans=trans, initial='s0', symbols=symbols)
}

input_str <- readline(prompt = 'Enter binary (example: 01011): ')

ex_moore <- moore_parity_example()
cat('Moore Machine determines its output based entirely on the room (state/binary) it is currently standing in.\n')
cat('When you give it an input, it uses that input as a command to either switch binary or stay put.\n')
cat('Because it always shouts the code of its current room before looking at any data, its final output string will always be one digit longer than the input you gave it, because it always start with 0 first.\n')

cat('Input:', input_str, '\n')
r_moore <- process_moore(ex_moore$trans, ex_moore$outputs, ex_moore$initial, input_str, ex_moore$symbols)
cat('States:', paste(r_moore$states, collapse=' -> '), '\n')
cat('Outputs:', paste(r_moore$outputs, collapse=' '), '\n\n')

ex_mealy <- mealy_01_detector()
cat('Mealy Machine determines its output based on a reaction to the live action you just took.\n')
cat('It looks at both the room you are currently in and the incoming input bit at the exact same time to decide what to shout; if the current input is 0 and the next one is one it will shout 1 on the next digit, otherwise it is 0 thus the \'01\' detector.\n')
cat('Because it only reacts when an input is actively processed, the length of its output string perfectly matches the length of your input.\n')

cat('Input:', input_str, '\n')
r_mealy <- process_mealy(ex_mealy$trans, ex_mealy$initial, input_str, ex_mealy$symbols)
cat('States:', paste(r_mealy$states, collapse=' -> '), '\n')
cat('Outputs:', paste(r_mealy$outputs, collapse=' '), '\n')
