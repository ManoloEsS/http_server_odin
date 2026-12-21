package main

import "core:fmt"
import "core:net"
import "core:thread"


main :: proc() {
	local_addr, ok := net.parse_ip4_address("127.0.0.1")
	if !ok {
		fmt.println("Failed to parse IP address")
		return
	}

	endpoint := net.Endpoint {
		address = local_addr,
		port    = 8080,
	}

	sock, err := net.listen_tcp(endpoint)
	if err != nil {
		fmt.println("Failed to listen on TCP")
		return
	}

	fmt.printfln("Listening on TCP: %s", net.endpoint_to_string(endpoint))
	for {
		cli, source, err_accept := net.accept_tcp(sock)
		if err_accept != nil {
			fmt.println("Failed to accept TCP connection")
			continue
		}
		fmt.printfln(
			"Request source: %v, port: %d",
			source.address,
			source.port,
		)
		thread.create_and_start_with_poly_data(cli, handle_conn)
	}

	net.close(sock)
	fmt.println("Closed socket")
}

handle_conn :: proc(client_conn: net.TCP_Socket) {
	buffer: [256]u8
	for {
		bytes_recv, err_recv := net.recv_tcp(client_conn, buffer[:])
		if err_recv != nil {
			fmt.println("Failed to receive data")
		}

		received := buffer[:bytes_recv]
		// request-line   = method SP request-target SP HTTP-version
		if len(received) == 0 || is_empty(received) {
			fmt.println("Disconnecting client")
			break
		}
		fmt.printfln(
			"Server received [ %d bytes ]: %s",
			len(received),
			received,
		)

		bytes_sent, err_send := net.send_tcp(client_conn, received)
		if err_send != nil {
			fmt.println("Failed to send data")
		}
		sent := received[:bytes_sent]
		// status-line = HTTP-version SP status-code SP [ reason-phrase ]

		fmt.printfln("Server sent [ %d bytes ]: %s", len(sent), sent)
	}
	net.close(client_conn)
}

is_empty :: proc(bytes: []u8) -> bool {
	return(
		(len(bytes) == 2 && bytes[0] == '\r' && bytes[1] == '\n') ||
		(len(bytes) == 1 && bytes[0] == '\n') \
	)
}
