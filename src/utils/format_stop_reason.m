function text = format_stop_reason(stop_reason)
% FORMAT_STOP_REASON Return a readable summary for a stop reason code.

switch char(stop_reason)
    case 'stationarity'
        text = 'Stationarity tolerance reached.';
    case 'max_iter'
        text = 'Maximum iteration count reached.';
    case 'numerical_failure'
        text = 'Terminated due to a numerical failure.';
    otherwise
        text = 'Unknown stop reason.';
end
end
