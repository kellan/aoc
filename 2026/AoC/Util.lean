-- shared helpers for all days

-- like include_str, but trims leading/trailing whitespace from the file contents
macro "include_trimmed " path:str : term =>
  `((include_str $path).trimAscii.toString)
