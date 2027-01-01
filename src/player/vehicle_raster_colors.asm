; Vehicle raster fade step 0. The scanline byte indexes 256 BGR555 words.
; RasterPaletteHandlerTemplate uploads three consecutive colors starting at that index.
VehicleRasterColors0:
	from_rom 3f:7000
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555

; Vehicle raster fade step 1, indexed by scanline color offset.
VehicleRasterColors1:
	from_rom 3f:7200
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555

; Vehicle raster fade step 2, indexed by scanline color offset.
VehicleRasterColors2:
	from_rom 3f:7400
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555

; Vehicle raster fade step 3, indexed by scanline color offset.
VehicleRasterColors3:
	from_rom 3f:7600
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555

; Vehicle raster fade step 4, indexed by scanline color offset.
VehicleRasterColors4:
	from_rom 3f:7800
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555

; Vehicle raster fade step 5, indexed by scanline color offset.
VehicleRasterColors5:
	from_rom 3f:7a00
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555

; Vehicle raster fade step 6, indexed by scanline color offset.
VehicleRasterColors6:
	from_rom 3f:7c00
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555

; Vehicle raster fade step 7, indexed by scanline color offset.
VehicleRasterColors7:
	from_rom 3f:7e00
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
	dw ?*8 ; constant, BGR555
