package socket

import "core:io"
import "core:net"

Socket_Reader :: struct {
	sock: net.TCP_Socket,
}

@(private = "package")
_socket_reader_proc :: proc(
	strm_data: rawptr,
	mode: io.Stream_Mode,
	buf: []u8,
	offset: i64,
	whence: io.Seek_From,
) -> (
	n: i64,
	err: io.Error,
) {
	sr := (^Socket_Reader)(strm_data)
	#partial switch mode {
	case .Read:
		return io._i64_err(socket_reader_read(sr, buf))
	case .Query:
		return io.query_utility({.Read, .Query})
	}
	return 0, .Unsupported
}

socket_to_stream :: proc(sr: ^Socket_Reader) -> (s: io.Stream) {
	s.data = sr
	s.procedure = _socket_reader_proc
	return
}

socket_reader_read :: proc(sr: ^Socket_Reader, buf: []u8) -> (int, io.Error) {
	bytes, err := net.recv_tcp(sr.sock, buf[:])
	if err != nil {
		return 0, io.Error.Unknown
	}

}
