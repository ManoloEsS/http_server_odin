package request

import "core:io"

Request_State :: enum {
	req_line,
}

Request :: struct {
	request_state: Request_State,
	request_line:  Request_Line,
}

Request_Line :: struct {
	method:  string,
	path:    string,
	version: string,
}

Parse_Error :: enum {
	None,
	Malformed_Request_Line,
}

parse_request_line :: proc(raw_line: []u8) -> (Request_Line, Parse_Error) {
	return Request_Line{}, Parse_Error.None
}

request_from_reader :: proc(reader: io.Reader) -> Request {
	// create buffer
	// start loop:
	// // io.read(reader, buff[filled:]) reader reads and adds to the buffer
	// // // reader.procedure(reader.data, .READ, the slice, ...)
    // // // // socket_reader_proc (.READ)
    // // // // socket_reader_read(sr, slice)
    // // // // recv_tcp(sr.stock, slice)
    // // filled += n
    // // parse buf[:filled] check if reached a \r\n
}
