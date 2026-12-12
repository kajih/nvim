FENNEL ?= fennel

lua/sneak/init.lua: fnl/sneak/init.fnl
	@mkdir -p $(dir $@)
	@printf -- '-- Generated from fnl/sneak/init.fnl by `make`. Do not edit.\n' > $@
	$(FENNEL) --compile $< >> $@

.PHONY: clean
clean:
	rm -f lua/sneak/init.lua
