function package_root = get_package_root()
% GET_PACKAGE_ROOT Return the standalone package root directory.

this_dir = fileparts(mfilename('fullpath'));
package_root = fileparts(fileparts(this_dir));
end
