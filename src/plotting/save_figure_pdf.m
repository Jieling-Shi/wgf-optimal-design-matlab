function save_figure_pdf(fig_handle, output_pdf_path, figW, figH)
% SAVE_FIGURE_PDF Save a figure as a fixed-size PDF.

output_dir = fileparts(output_pdf_path);
if ~isempty(output_dir) && exist(output_dir, 'dir') ~= 7
    mkdir(output_dir);
end

set(fig_handle, 'PaperUnits', 'centimeters');
set(fig_handle, 'PaperPosition', [0 0 figW figH]);
set(fig_handle, 'PaperSize', [figW figH]);
print(fig_handle, output_pdf_path, '-dpdf', '-r300');
end
