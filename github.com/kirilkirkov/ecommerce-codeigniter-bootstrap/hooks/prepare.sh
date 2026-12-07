#!/bin/bash
# Account shell, after the clone and before anything is built. The recipe's
# files/ are already in the checkout by the time this runs.
#
# One thing to settle before Apache binds: upstream's installation.php is a
# first-visitor-wins installer with no authentication, and its GET page prints
# application/config/database.php's own password into the HTML:
#
#     <input ... name="password" value="<?php echo h($prefill['password']) ?>">
#
# panelalpha-setup.php does the install from the deploy instead (write the
# config, import database.sql once, seed the generated administrator login,
# write installed.lock). installation.php therefore has nothing left to do,
# and it comes back with every clone -- ~/project is emptied and re-cloned on
# each deploy -- so the removal is here rather than a one-off.
set -e
cd ~/project

if [ ! -f index.php ] || [ ! -f database.sql ] || [ ! -d application/config ]; then
    echo "[ecommerce-codeigniter] no index.php, database.sql or application/config -- this is not an Ecommerce-CodeIgniter-Bootstrap checkout" >&2
    exit 1
fi

rm -f installation.php
