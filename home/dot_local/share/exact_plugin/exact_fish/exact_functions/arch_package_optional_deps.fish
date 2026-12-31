function arch_package_optional_deps \
    --description 'Show all missing optional dependencies'

    pacman --query --info | awk '
      /^Name/ {pkg = $3}
      /^Optional Deps/ {in_opt = 1; found = 0; next}
      in_opt {
        if (/^[A-Z]/) {in_opt = 0}
        else if (!/None/ && !/installed/) {
          if (!found) {print "\n" pkg ":"; found = 1}
          print "  " $0
        }
      }
    '
    or return "$status"
    return "$pipestatus[1]"
end
