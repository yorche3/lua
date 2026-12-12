rockspec_format = "3.0"

package = "efficient_sort"
version = "dev-1"
source = {
   url = "git+ssh://git@github.com/yorche3/lua.git"
}
description = {
   homepage = "*** please enter a project homepage ***",
   license = "*** please specify a license ***"
}
dependencies = {
   "lua >= 5.3",
}
build_dependencies = {
}
build = {
   type = "builtin",
   modules = {}
}
test_dependencies = {
   "busted",
}
