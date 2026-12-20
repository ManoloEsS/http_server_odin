package request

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
