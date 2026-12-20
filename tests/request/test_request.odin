package request_tests

import req "../../src/request"
import "core:testing"

@(test)
test_parse_request_line :: proc(t: ^testing.T) {
	Test_Case :: struct {
		name:           string,
		input:          string,
		expected:       req.Request_Line,
		expected_error: req.Parse_Error,
	}

	test_cases := []Test_Case {
		{
			name = "Successful parsing of request line\r\n",
			input = "GET /test/path HTTP/1.1",
			expected = req.Request_Line {
				method  = "GET",
				path    = "/test/path",
				version = "1.1",
			},
			expected_error = .None,
		},
		{
			name           = "Malformed request line",
			input          = "GET /wrong /path HTTP/1.1\r\n",
			expected       = req.Request_Line{},
			expected_error = .Malformed_Request_Line,
		},
	}

	for tc in test_cases {
		req_line, err := req.parse_request_line(transmute([]u8)(tc.input))

		err_match := testing.expectf(
			t,
			tc.expected_error == err,
			"Test: %s. Expected error to be %v, got %v",
			tc.name,
			tc.expected_error,
			err,
		)

		if !err_match {
			continue
		}

		testing.expectf(
			t,
			req_line == tc.expected,
			"Test: %s. Expected value to be %v, got %v",
			tc.name,
			tc.expected,
			req_line,
		)
	}
}
