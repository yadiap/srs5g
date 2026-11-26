# GraphQL operations

Every GraphQL operation the SRS5G web app sends, extracted from the production
bundle (app version 1.4) and stored in [`priv/graphql_catalog.json`](../priv/graphql_catalog.json).
Use them through [`Srs5g.Catalog`](../lib/srs5g/catalog.ex).

Some `template` entries now have a typed function in `Srs5g` instead: the RPL
asesor queries (`ASESOR_FAKULTAS` role). See the RPL asesor table in the
[README](../README.md#rpl-asesor-graphql).

```elixir
{:ok, data} = Srs5g.Catalog.run(client, "getAllFakultas", %{"limit" => 10, "skip" => 0})
{:ok, names} = Srs5g.Catalog.names(:query)
```

## Summary

| Kind | Count |
|------|-------|
| Query | 795 |
| Mutation | 431 |
| **Total** | **1226** |

| Document status | Hosts | Meaning |
|-----------------|-------|---------|
| `ok` | 606 | Validated against the live schema; `run/4` works |
| `template` | 309 | Built with JS string interpolation; fill placeholders by hand |
| `stale` | 30 | Field exists, but the document uses a field or argument the schema dropped |
| `unverified` | 431 | Mutations; never sent, because they write data |

Hosts: `srs` = `https://api-srs.ut.ac.id/backend-srs/api/graphql`,
`kelulusan` = `https://api-srs.ut.ac.id/kelulusan/api/graphql`,
`sia` = `https://api-sia.ut.ac.id/backend-sia/api/graphql`.

A field listed under both `srs` and `sia` can return a **different type** on
each host. `run/4` prefers the first host whose document is `ok`; pass
`:endpoint` to choose.

## Queries

### kelulusan (57)

| Operation | Status | Variables |
|-----------|--------|-----------|
| `CheckDataPenjaringan1on1` | template | — |
| `dataCalonMhsYudisium` | ok | `idMasa:Int!`, `idProdi:Int!`, `tahapYudisium:String` |
| `findCalonTAPByNim` | template | — |
| `findCalonTAPByProdi` | template | — |
| `findCalonTAPByUpbjj` | template | — |
| `findDataMahasiswaPenundaan` | template | — |
| `findDataValidasi` | template | — |
| `findInfoMahasiswaPenjaringan` | template | — |
| `GenerateDataLulusan` | ok | `masa:String!` |
| `generateFormatPisn` | ok | `input:GenerateFormatPisnInput!` |
| `GetBatchPemadananYudisium` | ok | `idMasa:Int!`, `search:String` |
| `getDaftarKelulusan` | template | — |
| `getDataBelumValidasiKelulusanPpg` | ok | `idMasa:Int!`, `idProdiPpg:Int!` |
| `getDataDropMataKuliah` | template | — |
| `getDataEntryYudisium` | ok | `kodeProdi:String!`, `masa:String!`, `tahap:Int` |
| `getDataPemadananYudisium` | template | — |
| `getDataPembatalan` | template | — |
| `getDataPembatalanEntryYudisium` | template | — |
| `getDataPribadiAlumni` | template | — |
| `getDataSKRektor` | ok | — |
| `getDataSudahValidasiKelulusanPpg` | ok | `idMasa:Int!`, `idProdiPpg:Int!`, `isRejected:Boolean` |
| `getDataUpdateIPKOtomatis` | ok | — |
| `getDataWisudawan` | template | — |
| `getDataYudisiumOtomatis` | ok | — |
| `getEligibleDataForSkRektor` | ok | `filter:String!` |
| `getFailedDataPenjaringanUkPpg` | ok | `idMasa:Int!`, `idProdiPpg:Int!` |
| `getFailedDataPenjaringanYudisiumPpg` | ok | `idMasa:Int!`, `idProdiPpg:Int!` |
| `getHasilPenjaringanTAP` | ok | — |
| `GetInfoEntryYudisium` | ok | `payload:InfoEntryYudisiumArgs!` |
| `getListPejabat` | ok | — |
| `getListRektorByDataSk` | ok | — |
| `GetLogGagalEntryYudisium` | ok | `payload:ArgEnrtyYudisum` |
| `getLovTahapPenjaringan` | ok | — |
| `GetMasaInfoEntryYudisium` | ok | — |
| `getMasaUpdateIpPpg` | ok | — |
| `getMasaYudisiumPpg` | ok | — |
| `getPeriodeWisuda` | ok | — |
| `getProdiIPK` | ok | — |
| `getProgramStudi` | ok | `kodeJenisProgramStudi:String!` |
| `GetProgramStudiEntryYudisium` | ok | — |
| `GetProgramStudiInfoEntryYudisium` | ok | — |
| `getProgramStudiYudisium` | ok | `idJenisProgram:Int!` |
| `getSkRektorPpg` | ok | `idMasa:Int!`, `idProdi:Int!`, `tahap:Int` |
| `getStatusUpdateIpPpg` | ok | `idMasa:Int!`, `idProdiPpg:Int!` |
| `getSuccessDataPenjaringanUkPpg` | ok | `idMasa:Int!`, `idProdiPpg:Int!` |
| `getSuccessDataPenjaringanYudisiumPpg` | ok | `idMasa:Int!`, `idProdiPpg:Int!` |
| `jenisFormatPisn` | ok | — |
| `jenisProdi` | ok | — |
| `jenisProgramStudi` | ok | — |
| `lovMasa` | ok | — |
| `masaPenjaringanUkPpg` | ok | — |
| `masaPenjaringanYudisiumPpg` | ok | — |
| `masaValidasiPenjaringanYudisiumPpg` | ok | — |
| `masaYudisium` | ok | — |
| `periodeWisuda` | ok | — |
| `prodi` | ok | — |
| `tinjauNoSkYudisium` | template | — |

### kelulusan+srs (6)

| Operation | Status | Variables |
|-----------|--------|-----------|
| `getDataPendidikanAkhir` | ok, stale | — |
| `getJenisProgram` | ok, stale | — |
| `getMasa` | template, template | — |
| `getMasaById` | stale, ok | `id:Int!` |
| `getStatusValidasi` | stale, ok | — |
| `status` | ok, stale | — |

### sia (5)

| Operation | Status | Variables |
|-----------|--------|-----------|
| `GetDataPribadiPpg` | ok | `nim:String` |
| `getGradeHasilUjianPpg` | ok | `noIdentitas:String` |
| `getGradeRecordsPpg` | ok | `noIdentitas:String` |
| `getStatusGuruAktif` | ok | — |
| `getTingkatMengajarAktif` | ok | — |

### sia+srs (144)

| Operation | Status | Variables |
|-----------|--------|-----------|
| `Agama` | ok, ok | — |
| `cekBentrokAllBill` | ok, ok | `payload:CekBentrokAllBilInPayload!` |
| `cekKesesuaianKaril` | template, template | — |
| `cekMasaRegistrasiAktif` | stale, ok | — |
| `CekMatakuliahPilihan` | ok, ok | `payload:PilihanPayload!` |
| `cekMtkRegister` | ok, ok | `payload:CekMtkRegisterInPayload!` |
| `cekMtkRegisterPps` | stale, ok | `payload:CekMtkRegisterSipasPayload!` |
| `cekMtkRegisterSipas` | ok, ok | `payload:CekMtkRegisterSipasPayload!` |
| `cekProdiMtk` | ok, ok | `payload:CekProdiMtkInPayload!` |
| `cekSksAmbil` | ok, ok | `payload:CekSksAmbilInPayload!` |
| `cekSksLebih` | ok, ok | `payload:CekSksLebihInPayload!` |
| `cekStatusMtkUlang` | ok, ok | `payload:CekStatusMtkUlangInPayload!` |
| `cekSyaratTempuh` | ok, ok | `payload:CekStatusMtkSyaratInPayload!` |
| `cekWilayahUjianAktif` | ok, ok | `payload:CekWilayahUjianAktifInPayload!` |
| `checkNimAsalPikma` | template, template | — |
| `chekBillingPending` | template, template | — |
| `daftarMtkTapNonSipas` | template, template | — |
| `Disabilitas` | ok, ok | — |
| `getAlamatKirimBaById` | template, template | — |
| `getAllAgama` | stale, ok | — |
| `getAllBillMhs` | template, template | — |
| `getAllBukaTutupRegistrasi` | stale, ok | `limit:Int`, `search:String!`, `skip:Int` |
| `getAllDataMatakuliahTuton` | template, template | — |
| `getAllJenisSuo` | ok, ok | — |
| `getAllLokasiUjianSuo` | stale, ok | `isTestMasuk:Boolean`, `kodeUpbjj:String` |
| `getAllMtkTawar` | ok, ok | `payload:GetAllMtkTawarInPayload!` |
| `getAllNegara` | ok, ok | — |
| `getAllProvinsiShipping` | ok, ok | — |
| `getAllStatusKerja` | ok, ok | — |
| `getBerkasAlihKredit` | template, template | — |
| `getBerkasAlihKreditSkema` | stale, ok | `idCmhs:Int` |
| `getBerkasDifabel` | stale, ok | `idCmhs:Int!` |
| `getBerkasMbkm` | stale, ok | `nim:String` |
| `getBerkasProdiPenyelenggaraRpl` | template, template | — |
| `getBerkasRpl` | stale, ok | `idCmhs:Float` |
| `getBerkasTambahan` | template, template | — |
| `getBerkasWajib` | template, template | — |
| `getBiayaBahanAjar` | ok, ok | `payload:GetBiayaBahanAjarInPayload!` |
| `getBillMhsByMasaBerjalan` | ok, ok | `payload:InputPayload!` |
| `getBillMhsPpsByMasaBerjalan` | stale, ok | `payload:InputPpsPayload!` |
| `getBukaTutupSipas` | template, template | — |
| `getDaftarMtkMbkmByProdi` | template, template | — |
| `getDaftarNilaiKeseluruhan` | template, template | — |
| `getDataAgendaById` | ok, ok | `id:Int!` |
| `getDataAlamatKirimBa` | template, template | — |
| `getDataAssesmentRpl` | stale, ok | — |
| `getDataMbkm` | template, template | — |
| `getDetailBilling` | template, template | — |
| `getDetailLayananPps` | template, template | — |
| `getDetailLayananSipas` | template, template | — |
| `getDetailListPeragaanMbkmNonPer` | template, template | — |
| `getDetailPokjar` | template, template | — |
| `getDnuMhs` | template, template | — |
| `getDpNonSipas` | ok, ok | `payload:InNpPayload!` |
| `getDpPps` | stale, ok | `payload:InputPpsPayload!` |
| `getDpSipasDn` | stale, ok | `payload:InputPayload!` |
| `getHargaSuo` | template, template | — |
| `getInformasiApprovalBerkasRpl` | stale, ok | `nac:String!` |
| `getInformasiBilling` | template, template | — |
| `getInformasiSksPps` | template, template | — |
| `getInformasiSksSipas` | stale, ok | `idMhs:Int!` |
| `getInsider` | stale, ok | `nim:String` |
| `getJurusanAsalAdmisi` | template, template | — |
| `getKabko` | ok, ok | `idProvinsi:Int!` |
| `getKabkoByProvinsiShipping` | ok, ok | `idProvinsi:String!` |
| `getKabupatenKotaKecamatan` | ok, ok | `kurir:String!` |
| `getKapasitasSuo` | template, template | — |
| `getKecamatanByKabkoProvinsiShipping` | template, template | — |
| `getKegiatanMbkm` | template, template | — |
| `getKelurahanByKabkoProvinsiKecamatanShipping` | template, template | — |
| `getKodePosByKabkoProvinsiKecamatanKelurahanShipping` | template, template | — |
| `GetKuotaLokasiUjianSipas` | ok, ok | `payload:KuotaLokasiUjianPayload!` |
| `GetKuotaLokasiUjianUoSipas` | ok, ok | `payload:KuotaLokasiUjianUoPayload!` |
| `GetKuotaSesiUjianSipas` | ok, ok | `payload:KuotaSesiUjianPayload!` |
| `GetKuotaTanggalUjianSipas` | ok, ok | `payload:KuotaTanggalUjianPayload!` |
| `getKurir` | ok, ok | — |
| `getListBidangMinat` | template, template | — |
| `getListLokasiUjianPerMatakuliahPps` | template, template | — |
| `getListPokjar` | stale, ok | `idUpbjj:Int` |
| `GetListPokjar` | stale, ok | `idUpbjj:Int!` |
| `getListProgramMbkm` | template, template | — |
| `getListSesiUjianPerMatakuliahPps` | template, template | — |
| `getListTanggalSesiUAOPPps` | template, template | — |
| `getListTanggalUjianPerMatakuliahPps` | template, template | — |
| `getLokasiUjianUAOPNonSipas` | template, template | — |
| `getLokasiUjianUONonSipas` | template, template | — |
| `getLokasiUjianUTMNonSipas` | template, template | — |
| `GetLokasiUjianUtmSipas` | ok, ok | `payload:LokasiUjianUtmPayloadInput!` |
| `getMasaRegPps` | ok, ok | — |
| `getMasaRpl` | ok, ok | — |
| `getMasaSuo` | ok, ok | `idJenisSuo:Int!`, `idMasaRegistrasi:Int!` |
| `getMataKuliahSuo` | template, template | — |
| `getMtkBidangMinat` | template, template | — |
| `getMtkDetailBa` | ok, ok | `payload:GetMtkDetailBaInPayload!` |
| `getMtkMatrikulasi` | template, template | — |
| `getMtkUjulPps` | ok, ok | `payload:mtkUjulPpsPayload!` |
| `getMtkUjulSipas` | template, template | `payload:mtkUjulSipasPayload!` |
| `getMtkUjulTapSipas` | ok, ok | `nim:String!` |
| `getMtkUpdateBil` | ok, ok | `noBilling:String!` |
| `getNotifikasiSimpanPps` | ok, ok | `payload:notifikasiSimpanPpsPayload!` |
| `getNotifikasiSimpanSipas` | ok, ok | `payload:notifikasiSimpanSipasPayload!` |
| `getOngkirOpsi` | ok, ok | `payload:GetOngkirOpsiInPayload!` |
| `getOngkirWb` | ok, ok | `payload:GetOngkirWbInPayload!` |
| `getPaketPps` | template, template | — |
| `getPaketSipas` | stale, ok | `payload:InputPayload!` |
| `getPendidikanAkhirAdmisi` | template, template | `idJenisProgram:Int`, `idProgramStudi:Int`, `statuspengajuanAlihkredit:Int` |
| `getPeragaanAlihKreditByNim` | template, template | — |
| `getPeragaanAlihKreditByNimDetail` | template, template | — |
| `getPeragaanPengajuanMbkmNonPerkuliahan` | template, template | — |
| `getPeragaanRegistrasiMbkm` | template, template | — |
| `getProdiAsalAdmisi` | template, template | `kodePtDikti:String`, `namaJenjangPendidikanAkhir:String` |
| `getSekolahAsalAdmisi` | ok, ok | `namaSekolah:String!` |
| `getServerTime` | ok, ok | — |
| `getServerTimeSia` | ok, ok | — |
| `getSesiUjianUONonSipas` | template, template | — |
| `getSipasAdmisi` | template, template | `idNegara:Int`, `idProgramStudi:Int!`, `idUpbjj:Int!` |
| `getSkemaUjianPps` | template, template | — |
| `GetSkemaWilayahUjianSipas` | ok, ok | `idWilayahUjian:Int`, `nim:String` |
| `getSksAll` | ok, ok | `nim:String!` |
| `getStudentsVote` | stale, ok | `optionId:Int!` |
| `GetTanggalSesiUaopSipas` | ok, ok | `payload:TanggalSesiUaopPayload!` |
| `getTanggalUjianUONonSipas` | template, template | — |
| `getTanggalUjianUONonSipasTap` | template, template | — |
| `getTempatUjianPps` | template, template | — |
| `getTempatUjianSipas` | stale, ok | `payload:InputPayload!` |
| `getUjulPps` | template, template | — |
| `getUjulSipas` | template, template | — |
| `getUpbjjAdmisi` | template, template | `idJenjang:Int!`, `idProdi:Int!`, `isRpl:Boolean` |
| `getVotes` | stale, ok | — |
| `getWilayahUjianAll` | ok, ok | `payload:GetAllWIlayahUjianInPayload!` |
| `getWilayahUjianByName` | ok, ok | `payload:SearchWIlayahUjianInPayload!` |
| `infoRegistrasiMtk` | stale, ok | `payload:InfoRegistrasiMtkInPayload!` |
| `jumlahBillingNonSipas` | template, template | — |
| `masaRegistrasi` | ok, ok | — |
| `mySession` | stale, ok | — |
| `notifikasiSimpanMbkm` | template, template | — |
| `searchAgama` | ok, ok | — |
| `searchKabko` | template, template | — |
| `SearchKabko` | ok, ok | `idProvinsi:Int!` |
| `searchLamaAjar` | stale, ok | — |
| `searchMtkTawarByKode` | ok, ok | `payload:SearchMtkInPayload!` |
| `searchPos` | template, template | — |
| `searchProv` | ok, ok | — |
| `searchProvinsi` | ok, ok | — |

### srs (583)

| Operation | Status | Variables |
|-----------|--------|-----------|
| `AjuanSanggah` | ok | — |
| `CalculateBiaya` | ok | `idsMatakuliah:[Int!]!` |
| `calculateBiayaSkemaUjian` | ok | `kategori:String`, `payload:[PayloadUbahSkema!]!` |
| `canGantiSkemaUjian` | ok | `kategori:String`, `nim:String!` |
| `CanRegistrasiMtkRemedialUo` | ok | `nim:String!` |
| `catatanValidasiBillingAop` | ok | — |
| `cekLokasiRealokasiMasal` | ok | `idJenisRuang:Float`, `idLokasiUjianBaru:Float!`, `idLokasiUjianLama:Float!`, `idMasa:Float!`, `ruanganBaru:Float`, `ruanganLama:Float`, `tanggalUjianBaru:String`, `tanggalUjianLama:String` |
| `cekMasaRegistrasiAktifPenjadwalan` | ok | — |
| `cekPemampatanRuangLokasiUjian` | ok | `payload:ProsesPemampatanPayload!` |
| `cekStatusAssesment` | template | — |
| `cekValidDpLju` | ok | `idTmpLju:Float!`, `kodeNaskah:String!`, `nim:String!`, `tanggalLahirMahasiswa:String!` |
| `checkDataMahasiswaPT` | template | — |
| `checkNimMahasiswaSipas` | template | — |
| `checkNimMahasiswaSipasDetail` | template | — |
| `DaftarMatakuliahSkemaUjianV2` | ok | `nim:String!` |
| `dataDetailDpLulusan` | ok | `idDp:Float!` |
| `dataGrade` | template | — |
| `dataGradeAkTransfer` | ok | — |
| `dataLaporDiriPpgOnBoarding` | ok | `limit:Int`, `search:String`, `skip:Int`, `sort:SortByEnum` |
| `dataMasterTipeTarif` | ok | — |
| `dataValidatorTarifNonSipas` | template | — |
| `detailDiri` | ok | `idDp:Float!` |
| `detailedDataMitigasi` | template | — |
| `detailedReportingMitigasi` | ok | `nim:String!` |
| `detailEvaluasi` | template | — |
| `detailMtkUtAsal` | template | — |
| `detailPendataanBatchLju` | template | — |
| `detailTarifNonSipas` | template | — |
| `dpNonsipasToSipas` | template | — |
| `entryIpkAsal` | template | — |
| `FindOneTarifMtkUlang` | ok | `findOneTarifMtkUlangId:Int!` |
| `generateKodeLokasiUjian` | ok | `idUpbjj:Float` |
| `get` | ok | — |
| `get5TeratasLaporanMhsBerdasarkanPerkerjaan` | template | — |
| `getActiveBulkAiValidation` | ok | — |
| `getActivities` | ok | — |
| `getAgama` | template | — |
| `GetAkredasiProgramStudiAsal` | ok | — |
| `getAktivasiKunci` | ok | `idMasa:Int!`, `idMatakuliah:Int!`, `kodeNaskah:String!` |
| `getAlamatbaruPengiriman` | template | — |
| `getAlamatLamaPengiriman` | template | — |
| `getAlamatPengirimanMahasiswaBelumValidasi` | template | — |
| `getAlamatPengirimanMahasiswaSudahValidasi` | template | — |
| `getAllAlokasiNim` | template | — |
| `getAllBeasiswa` | ok | `limit:Int!`, `skip:Int!` |
| `getAllBillAdmisiMhs` | ok | `kode_upbjj:String` |
| `getAllBillingPT` | template | — |
| `getAllBillingRegMtk` | ok | `filter:BillingMtkFilterPayload` |
| `getAllBillingSTE` | template | — |
| `getAllDataAgendaByUpbjj` | ok | — |
| `getAllDataKalenderAkademik` | ok | `limit:Int!`, `skip:Int!` |
| `getAllDataMasterKategoriSipas` | ok | — |
| `getAllDataProsesG0G4` | ok | `idMasa:Int!`, `idUpbjj:Int`, `nim:String` |
| `getAllFakultas` | ok | `limit:Int!`, `skip:Int!` |
| `getAllJadwalTestMasuk` | ok | — |
| `getAllJenisAk` | ok | — |
| `getAllJenisKelamin` | ok | — |
| `getAllJenisMasa` | ok | — |
| `getAllJenisMtk` | ok | — |
| `getAllJenisNilai` | ok | `limit:Int!`, `skip:Int!` |
| `getAllJenisPokjar` | ok | — |
| `getAllJenisProgram` | ok | — |
| `getAllJenisTarif` | ok | — |
| `getAllJenisUjian` | ok | `limit:Int!`, `skip:Int!` |
| `getAllJenjangPs` | ok | — |
| `getAllJurusanAsal` | ok | — |
| `getAllKabko` | ok | `limit:Int!`, `skip:Int!` |
| `getAllKabkoPokjar` | ok | — |
| `getAllKalenderAkademik` | ok | — |
| `getAllKewarganegaraan` | ok | — |
| `getAllKomponenSkorProdi` | ok | — |
| `getAllKurikulumHeader` | ok | — |
| `getAllLabelSemester` | ok | — |
| `getAllLamaStudi` | ok | — |
| `getAllMasa` | ok | — |
| `getAllMasaRelated` | ok | — |
| `getAllMasterGroup` | ok | — |
| `getAllMasterLayananSipas` | ok | — |
| `getAllMasterSipas` | ok | — |
| `GetAllMasterSipas` | ok | `limit:Int`, `search:String`, `skip:Int`, `sort:SortByEnum` |
| `getAllMasterSipasMahasiswa` | ok | `limit:Int`, `search:String`, `skip:Int` |
| `getAllMasterTarifSipas` | ok | `filter:FilterTarifSipasInput`, `limit:Int`, `skip:Int`, `sort:SortByEnum` |
| `getAllMasterUnit` | ok | — |
| `getAllMatakuliah` | ok | — |
| `getAllMitraTransaksi` | ok | — |
| `getAllPokjarUpbjj` | ok | — |
| `getAllPokjarUt` | ok | — |
| `getAllPosPokjar` | ok | `search:String` |
| `getAllProdiDikti` | ok | — |
| `getAllProdiPenyelenggaraRpl` | ok | — |
| `getAllProgramStudi` | ok | — |
| `getAllProgramStudiAsal` | ok | — |
| `getAllProgramStudiForFilter` | ok | — |
| `getAllProvinsi` | ok | `limit:Int!`, `skip:Int!` |
| `getAllPulau` | ok | `limit:Int!`, `skip:Int!` |
| `getAllSifatUjian` | ok | — |
| `getAllSipas` | ok | — |
| `getAllSipasByStatusAktif` | ok | — |
| `getAllSkemaRpl` | ok | — |
| `getAllSkemaUjian` | ok | — |
| `getAllStatusAktif` | ok | — |
| `getAllStatusDp` | ok | `limit:Int!`, `skip:Int!` |
| `getAllStatusDP` | ok | — |
| `getAllStatusGuru` | ok | — |
| `getAllStatusKawin` | ok | — |
| `getAllStatusKeyinNilai` | ok | — |
| `getAllStatusLulus` | ok | — |
| `getAllStatusNilai` | ok | `limit:Int!`, `skip:Int!` |
| `getAllStatusPs` | ok | — |
| `getAllStatusRow` | ok | — |
| `getAllStatusTagihan` | ok | — |
| `getAllStatusUjian` | ok | `limit:Int!`, `skip:Int!` |
| `getAllStrata` | ok | — |
| `getAllSumberDataMtk` | ok | `limit:Int!`, `skip:Int!` |
| `getAllSumberDataSpp` | ok | `limit:Int!`, `skip:Int!` |
| `getAllSumberInformasi` | ok | — |
| `getAllTarifMtkUlang` | ok | — |
| `getAllTarifNonSipas` | template | — |
| `getAllTingkatMengajar` | ok | — |
| `getAllTujuanMasuk` | ok | — |
| `getAllUpbjj` | ok | — |
| `getAllUpbjjForFilter` | ok | — |
| `getAllUpbjjPenyelenggara` | ok | `limit:Int!`, `masa:String!` |
| `getAllUpbjjPps` | ok | — |
| `getAllUpbjjSentra` | ok | — |
| `getAllWilayahTpu` | ok | — |
| `getAllYudisiumLawas` | ok | — |
| `getAllZonaWaktu` | ok | `limit:Int!`, `skip:Int!` |
| `getAntrianPraPemampatan` | template | `idMasa:Int`, `status:[String!]` |
| `GetBatchDetail` | ok | `batchJawaban:String!`, `idJenisProgram:Int!`, `idMasa:Int!` |
| `getBatchHapusBatch` | ok | `idMasa:Int!` |
| `getBeasiswa` | ok | `id:Int!` |
| `getBerkasAkpmm` | template | — |
| `getBerkasAlihKreditRegistrasiDp` | template | — |
| `getBerkasAlihKreditSerbaguna` | ok | `idPendidikanAkhir:Int`, `idProgramStudi:Int`, `nac:String` |
| `getBerkasAppFakultas` | ok | `nim:String` |
| `getBerkasPenilaianAkpmm` | ok | — |
| `GetBerkasPps` | ok | `id:Int` |
| `getBerkasPpsByFilter` | ok | `idCmhs:Int!`, `isFkip:Boolean` |
| `getBerkasWajibRegistrasiDp` | template | — |
| `getBerkasWajibSerbaguna` | ok | `idPendidikanAkhir:Int`, `idProgramStudi:Int`, `isDifabel:Boolean`, `isWna:Boolean`, `nac:String`, `pernahKuliah:Boolean` |
| `getBillingGantiSkema` | ok | `kategori:String`, `nim:String!` |
| `GetBillingPindahSkemaV2` | ok | `payload:BillingPindahSkemaV2Payload!` |
| `getBillingRemedialUo` | ok | `nim:String!` |
| `getBukaTutupById` | template | — |
| `getBukaTutupRealokasiUjianMahasiswa` | ok | — |
| `getBukaTutupTanggalUjian` | ok | `idMasa:Float!` |
| `getBulkAiValidationProgress` | ok | `jobId:String!` |
| `getByIdProgramStudiAsal` | ok | `id:Int!` |
| `getByNamePerguruanTinggiAsal` | template | — |
| `getDaftarPekerjaanLaporanMhsBerdasarkanPerkerjaan` | template | — |
| `getData` | ok | — |
| `getDataAssesmentPerolehan` | ok | — |
| `getDataBillingBeasiswa` | template | — |
| `getDataBillingBelumLunas` | template | — |
| `getDataBillingSatuan` | ok | `idBilling:Int!` |
| `getDataBlokMtkAlumni` | ok | `payload:CariPenataanBlokMtkAlumnisamaPayload!` |
| `getDataBlokMtkKerjasama` | ok | `payload:CariPenataanBlokMtkKerjasamaPayload!` |
| `getDataCalonMahasiswaTestMasuk` | ok | `id:Int!` |
| `getDataCalonMhs` | ok | — |
| `GetDataFlaggingMouBeasiswa` | ok | `idMasa:Float!`, `nim:String!` |
| `getDataHargaPembayaranBillingSte` | ok | `payload:BillingPembayaranStePayload!` |
| `getDataJenisEntryTap` | ok | — |
| `getDataKeyinKategoriGrade` | template | — |
| `getDataKonflikBatalPraPemampatan` | ok | `jobId:String!` |
| `getDataMahasiswaEntryBeasiswa` | template | — |
| `getDataMahasiswaLju` | ok | `nim:String!` |
| `getDataMahasiswaPps` | ok | `idProdi:Int!`, `idUpbjj:Int!`, `masa:String`, `nac:String`, `skip:Int` |
| `getDataMahasiswaValidasiBillingAop` | ok | `idValidasiAop:Float!` |
| `getDataMasterLokasiUjian` | template | — |
| `getDataMasterSipas` | template | — |
| `getDataMasterSipasMahasiswa` | template | — |
| `getDataMatakuliah` | ok | — |
| `getDataMatakuliahG0G4` | ok | `idMasa:Int!`, `idUpbjj:Int`, `nim:String!` |
| `getDataMatakuliahTapm` | ok | `jenis:String!`, `masa:String!` |
| `getDataMatrikulasi` | ok | `id:Int!` |
| `getDataMtkAssesmentTransfer` | template | — |
| `getDataMtkFormulir` | ok | `forceValidation:Boolean!`, `idMhs:Int!` |
| `getDataPenataanSemester` | template | — |
| `getDataPenataanSemesterDetail` | template | — |
| `getDataPokjarInfoMhs` | template | — |
| `getDataPribadiValid` | ok | `limit:Int`, `orderBy:DataPribadiFieldsEnum`, `search:String`, `skip:Int`, `sort:SortByEnum`, `tahap:Int` |
| `getDataRealokasiUjianMahasiswa` | template | — |
| `getDataSerbagunaDpRpl` | template | — |
| `getDataSerbagunaMtk` | template | — |
| `getDataSerbagunaSkemaRpl` | template | — |
| `getDataSipasToNonsipas` | template | — |
| `getDataTarifMasterSipas` | template | — |
| `getDataTmpSuo` | ok | — |
| `getDataUbahJenisLayananSipas` | template | — |
| `getDataVerifikasi` | ok | `idCmhs:Int!`, `isTahap3:Boolean` |
| `getDetailAlamatPengirimanMahasiswaSudahValidasi` | template | — |
| `getDetailDataPribadiById` | ok | `id:Int!` |
| `getDetailDataRealokasiMasal` | ok | `idJenisRuang:Float!`, `idLokasiUjian:Float!`, `idMasa:Float!`, `idSesiUjian:String!`, `idSkemaUjian:Float!`, `ruangan:Float`, `tanggalUjian:String` |
| `getDetailDataValidasi` | ok | `forceValidation:Boolean`, `nac:String!` |
| `getDetailEvaluasiDataDiriHeader` | template | — |
| `getDetailHariLiburUjian` | ok | `payload:GetDetailHariLiburUjianPayload!` |
| `getDetailListJawaban` | template | — |
| `getDetailLju` | ok | `idJenisProgram:Int`, `idTmpLju:Float!` |
| `GetDetailMonitoringLokasiUjian` | ok | `limit:Int`, `payload:DetailMonitoringLokasiUjianPayload!`, `search:String`, `skip:Int` |
| `GetDetailMonitoringLokasiUjianByNim` | ok | `limit:Int`, `payload:DetailMonitoringLokasiUjianByNimPayload!`, `skip:Int` |
| `getDetailPaketPenataanSemester` | template | — |
| `getDetailPenataanTanggalUjian` | ok | `payload:GetDetailPenataanTanggalUjianPayload!` |
| `getDetailPokjarInfoMhs` | template | — |
| `getDetailPraPemampatan` | ok | `jobId:String!` |
| `getDetailProdiPenyelenggaraRpl` | template | — |
| `GetDetailValidasiPpg` | ok | `idMhs:Int!` |
| `getDirectory5g` | ok | `idCmhs:Int`, `isMasaMahasiswa:Boolean!` |
| `getEvaluasiDataDiri` | ok | — |
| `GetExistingMatchResults` | ok | `idMhs:Int!` |
| `getFakultasByProdi` | template | — |
| `getFakultasPps` | ok | `idJenjang:Int!`, `idMasa:Int!`, `idUpbjj:Int!` |
| `getHasilPenilaianKerja` | ok | `idCmhs:Int!` |
| `getIndexPenataanTanggalUjian` | ok | `payload:GetIndexPenataanTanggalUjianPayload` |
| `getInfoDataPribadiSementara` | ok | `id:Int!` |
| `GetInfoDataPribadiSementara` | ok | `id:Int!` |
| `getInfoDataPribadiSementaraSerbaguna` | template | — |
| `getInfoDataPribadiValidasiNim` | ok | `id:Int!` |
| `getInfoKalenderVerifikasiPps` | ok | — |
| `GetInfoMahasiswaSearchHistory` | ok | — |
| `getInfoMhsHukuman` | ok | `idMasa:Int!`, `idMataKuliah:Int!`, `nim:String!` |
| `getInfoMhsJoki` | ok | `idMasa:Int`, `nim:String` |
| `getInfoRuangBySkemaLokasi` | template | — |
| `getInfoSerbagunaLju` | template | — |
| `getInfoVerifikasi` | ok | `nac:String!` |
| `getInputBlokMtkAlumni` | ok | — |
| `getInputBlokMtkKerjasama` | ok | — |
| `getInsiders` | ok | `orderBy:String`, `sort:String` |
| `getJadwalRegistrasiTuton` | template | — |
| `getJadwalTestMasukPps` | ok | — |
| `getJenisBayar` | ok | — |
| `getJenisBayarSerbagunaBilling` | ok | — |
| `getJenisBayarSTE` | ok | — |
| `getJenisPenilaianRpl` | ok | — |
| `getJenisProgramGenerateNim` | ok | — |
| `getJenisSuoPps` | ok | — |
| `getJenisTes` | ok | — |
| `getJenisUjian` | ok | — |
| `getJenisUjianByLokasiUjian` | ok | `idMasa:Int!`, `idWilayahUjian:Int!` |
| `getJenjangAsal` | ok | — |
| `getJenjangTempuh` | template | `idStatusKewarganegaraan:Int!` |
| `getJpAktifasiBatch` | ok | — |
| `getJpAktivasiKunci` | ok | — |
| `getKalenderTarifNonSipas` | ok | — |
| `getKategoriPencarian` | ok | — |
| `getKegiatanBukaTutup` | ok | — |
| `getKeteranganPerSemester` | ok | `nim:String!`, `semester:String!` |
| `getKetersediaanUjianNonSipasMitigasi` | template | — |
| `getKomponenPenilaian` | ok | — |
| `GetKurikulumKesetaraanMtk` | ok | `payload:KurikulumKesetaraanMtkInput!` |
| `getLabelMasaPerbandinganSmaAsal` | template | — |
| `getLaporanDaftarMhsRpl` | template | — |
| `getLayananSipas` | template | — |
| `getListAktivasiMasa` | template | — |
| `GetListAlihKredit` | ok | — |
| `getListBatch` | ok | `idJenisProgram:Int!`, `idMasa:Int!` |
| `getListBatchByMasaLju` | ok | `idMasa:Float!` |
| `getListBeasiswaPerJenisProgram` | template | — |
| `getListBerkasPendukungLokasiUjian` | ok | `idLokasiUjian:Float!` |
| `getListBillingPembayaranSte` | template | — |
| `getListBillingUbahTpu` | ok | `nim:String!` |
| `getListBillMhsSerbagunaMtk` | template | — |
| `getListDataRealokasiMasal` | ok | `idJenisRuang:Float!`, `idLokasiUjian:Float!`, `idMasa:Float!`, `ruangan:Float`, `tanggalUjian:String` |
| `getListDiterimaValidasiBillingAop` | ok | `limit:Int`, `search:String`, `skip:Int`, `sort:SortByEnum` |
| `getListEntryBeasiswa` | ok | `idJenisProgram:Int`, `masa:String!`, `search:String`, `sort:SortByEnum` |
| `getListFormula` | template | — |
| `getListGagalSkoring` | template | — |
| `getListHasilPemampatanRuangLokasiUjian` | ok | `idLokasiUjian:Int`, `idUpbjj:Int`, `idWilayahUjian:Int`, `limit:Int`, `masa:String`, `search:String`, `skip:Int`, `status:String` |
| `getListInformasiMahasiswa` | ok | `cursor:Int`, `idKabko:Int`, `idProgramStudi:Int`, `idUpbjj:Int`, `limit:Int`, `search:String` |
| `getListJawaban` | template | — |
| `getListJenisAlihKreditBlok` | ok | — |
| `getListJenisD20an` | ok | — |
| `getListJenisLokasiUjian` | ok | — |
| `getListJenisPembayaranBillingSte` | ok | — |
| `getListJenisProgramAktivasiMasa` | ok | — |
| `getListJenisRuangPenataan` | ok | `idLokasiUjian:Float!` |
| `getListJenisRuangRealokasiUjianMahasiswa` | template | — |
| `getListJenisRuangRealokasiUjianMahasiswaMasal` | ok | `idLokasiUjian:Float!`, `idMasa:Float!` |
| `getListKursiPenataanRealokasiUjianMahasiswa` | ok | `idLokasiUjian:Float!`, `idSesiUjian:Float!`, `ruang:Float!`, `tanggalUjian:String!` |
| `getListLayananStudiSerbaguna` | template | — |
| `getListLju` | ok | `batchJawaban:String!`, `idJenisProgram:Int`, `idMasa:Float!` |
| `getlistLokasiRealokasiUjianMahasiswa` | ok | `idJenisRuang:Float!`, `idWilayahUjian:Float!`, `tanggalUjian:String` |
| `getListLokasiRealokasiUjianMahasiswaMasal` | ok | `idWilayahUjian:Float!` |
| `getListLokasiUjianPemampatanRuangLokasiUjian` | ok | `idWilayahUjian:Float!` |
| `getListLokasiUjianPenataanRuangUjian` | template | — |
| `getListMasaAktifPenataanRuang` | ok | — |
| `GetListMasaAktifPenataanRuang` | ok | — |
| `getListMasaKurikulum` | ok | `masa:String!` |
| `getListMasaLju` | ok | — |
| `getListMasaMasterSipasMahasiswa` | ok | — |
| `getListMasaMonitoringLokasiUjian` | ok | — |
| `getListMasaPenataanRuangUjian` | ok | — |
| `getListMasterLokasiUjian` | ok | `limit:Int`, `search:String`, `skip:Int`, `sort:SortDirectionLokasiUjianByEnum` |
| `getListMasterSipasTarifSipas` | ok | — |
| `getListMasterWilayahUjian` | template | — |
| `getListMatakuliahLju` | ok | `idMasa:Float!`, `search:String!` |
| `getListMhsMbkmValidasi` | template | — |
| `getListMonitoringLokasiUjian` | template | `limit:Int`, `search:String`, `skip:Int` |
| `getListNaskahByMasaMatakuliahLju` | ok | `idMasa:Float!`, `idMatakuliah:Float!` |
| `getListPenataanRuangUjian` | ok | `idLokasiUjian:Int!`, `idMasa:Int!`, `limit:Int`, `search:String`, `skip:Int` |
| `getListPencarianMhsSipas` | ok | — |
| `getListPksAksara` | template | — |
| `getListProdiMasaKurikulum` | ok | — |
| `getListProsesD20an` | ok | `limit:Int`, `search:String!`, `skip:Int`, `sort:SortByEnum` |
| `getListProsesSkoring` | template | — |
| `getListRuanganUjianPenataan` | ok | `idJenisRuang:Int!`, `idLokasiUjian:Int!`, `idMasa:Int!`, `tanggalUjian:String!` |
| `getListSemesterAlihKreditBlok` | ok | `nim:String!` |
| `getListSerbagunaDp` | template | — |
| `getListSerbagunaDpRpl` | template | — |
| `getListSesiUjianRealokasiUjianMahasiswa` | template | — |
| `getListSipas_SipasMhs` | template | — |
| `getListSipasUbahJenisLayanan` | template | — |
| `getListSKAksara` | template | — |
| `getListSkemaUjianPemampatanRuangLokasiUjian` | ok | — |
| `getListStatusGenerateMinimal` | ok | — |
| `getListTempatUjianD20an` | ok | `idJenisD20an:Float!`, `idUpbjj:Float!`, `search:String!` |
| `getListTempatUjianUbahTpu` | template | `idJenisProgram:Float!` |
| `getListUpbjjD20an` | ok | — |
| `getListUpbjjMonitoringLokasiUjian` | ok | — |
| `getListUpbjjPemampatanRuangLokasiUjian` | ok | — |
| `getListUtDaerahRealokasiUjianMahasiswa` | ok | — |
| `getListValidasiBillingAop` | ok | `limit:Int`, `search:String`, `skip:Int`, `sort:SortByEnum`, `statusValidasi:Int` |
| `getListWilayahRealokasiUjianMahasiswa` | template | — |
| `getListWilayahRealokasiUjianMasal` | ok | — |
| `getListWilayahUjian` | ok | — |
| `getListWilayahUjianPemampatanRuangLokasiUjian` | ok | `idUpbjj:Float!` |
| `getLogStatusValidasi` | ok | `nac:String!` |
| `getLokasiUjianByWilayahUjian` | template | — |
| `GetLokasiUnvalidasiRuangUjian` | ok | `wilayahId:Int!` |
| `getMahasiswaHukumanTataTertib` | template | — |
| `getMainJenisProgram` | ok | — |
| `getMasaAdmisiPps` | ok | — |
| `getMasaAktif` | ok | — |
| `getMasaAktifasiBatch` | ok | — |
| `getMasaAktifPemampatanRuangLokasiUjian` | ok | — |
| `GetMasaAktifPpg` | ok | — |
| `getMasaAktifRegMtk` | ok | — |
| `getMasaAktivasiKunci` | ok | — |
| `getMasaAsalTujuan` | ok | — |
| `GetMasaBerjalanTarifMtkUlang` | ok | — |
| `getMasaBillingTertinggal` | ok | — |
| `GetMasaGradeSatu` | ok | — |
| `getMasaHukuman` | ok | `nim:String!` |
| `getMasaJoki` | ok | — |
| `getMasaKurikulum` | template | — |
| `GetMasaKurikulumKeseteraanMtk` | ok | — |
| `getMasaMasterLayananSipas` | ok | — |
| `GetMasaOptionsForTarifSipas` | ok | — |
| `getMasaPenataanSipas` | ok | — |
| `getMasaRealokasiUjianMahasiswa` | ok | — |
| `getMasaUpdateJawaban` | ok | — |
| `GetMasaUpdateJawaban` | ok | — |
| `getMasterJenisWilayah` | ok | — |
| `getMasterStatusAkhir` | ok | — |
| `GetMasterUpbjjPokjar` | ok | — |
| `getMatakuliahBisaGantiSkema` | ok | `kategori:String`, `nim:String!` |
| `getMatakuliahEvaluasiDataDiri` | template | — |
| `getMatakuliahHukuman` | ok | `idMasa:Int!`, `nim:String!` |
| `getMatakuliahKeyinEdit` | template | — |
| `getMatakuliahRemedialUo` | ok | `nim:String!` |
| `getMatakuliahTataTertib` | ok | `idMasa:Int!`, `nim:String!` |
| `getMatakuliahTawar` | template | — |
| `getMatakuliahTawarKeyin` | template | — |
| `getMtkAktivasiKunci` | ok | `idMasa:Int!` |
| `getMtkBlokAlumni` | template | — |
| `getMtkBlokKerjasama` | template | — |
| `getMtkKonversiNonPerkuliahan` | template | — |
| `getMtkProdiPenyelenggaraRpl` | template | — |
| `getMtkSerbagunaLju` | ok | `payload:getMtkSerbagunaLjuPayload!` |
| `getMutu` | template | — |
| `getNaskahAktivasiKunci` | ok | `idJenisProgram:Int!`, `idMasa:Int!`, `idMatakuliah:Int!` |
| `getNegaraAsal` | ok | — |
| `getOneMasterGelar` | ok | `id:Float!` |
| `getOnePenataanSipas` | template | — |
| `GetOptionCategoryTarifMtkUlang` | ok | — |
| `GetOptionMasaTarifMtkUlang` | ok | — |
| `GetOptionMatakuliahTarifMtkUlang` | ok | — |
| `getPaketSerbaguna` | template | — |
| `getPenataanSipas` | ok | — |
| `getPendidikanAkhirPps` | ok | `nac:String!` |
| `getPendidikanAkhirSerbaguna` | template | — |
| `getPeragaanAlihKreditAjuanMtkRplByNim` | template | — |
| `getPeragaanDpByParams` | ok | `nim:String` |
| `getPerguruanTinggiAsal` | ok | `namaPerguruanTinggi:String!` |
| `getPos` | template | — |
| `getPratinjauBatalPraPemampatan` | ok | `jobId:String!` |
| `getPratinjauPemampatanRelokasi` | template | `input:PemampatanRelokasiInput!` |
| `getPratinjauPraPemampatan` | template | `input:PraPemampatanUnitInput!` |
| `getPratinjauRelokasiTujuan` | template | `input:PemampatanRelokasiInput!` |
| `getProdiAdmisiById` | template | — |
| `getProdiAdmisiUpbjj` | template | — |
| `GetProdiAdmisiUpbjj` | ok | `idJenjangTempuh:Int!`, `isWna:Boolean`, `statuspengajuanAlihkredit:Int` |
| `getProdiAdmisiUpbjjDps` | ok | `idJenjangTempuh:Int!`, `idStatusKewarganegaraan:Int!`, `statusPengajuanAlihKredit:Int!` |
| `getProdiAdmisiUpbjjSerbaguna` | template | — |
| `getProdiAsalBlokKerjasama` | ok | `idJenjangPendidikan:String!`, `name:String!` |
| `getProdiByJenisProgram` | template | — |
| `getProdiEvaluasiDataDiri` | template | — |
| `getProdiPembebasan` | ok | — |
| `getProdiPps` | ok | `idFakultas:Int`, `idJenjang:Int`, `masa:String!` |
| `getProdiTap` | ok | `payload:getProdiTahapPayload!` |
| `getProdiTawar` | ok | — |
| `getProgramStudiByStatusPs` | ok | — |
| `GetProgramStudiKesetaraanMtk` | ok | — |
| `getProgramStudiRegMtk` | ok | — |
| `getProgresPemampatanRuangLokasiUjian` | ok | `idTmpHasil:Int!` |
| `getProvinsi` | ok | `id:Int!` |
| `getRegisteredLokasiTestMasuk` | ok | `kodeUpbjj:String!` |
| `getRekapRpl` | template | — |
| `getRekomendasiBerkas` | ok | `idUser:Int!` |
| `getRincianLokasiPemampatanRuangLokasiUjian` | ok | `idHasil:String!` |
| `getRuangUjianRealokasiUjianMahasiswa` | template | — |
| `getRuangUjianRealokasiUjianMahasiswaMasal` | ok | `idJenisRuang:Float!`, `idLokasiUjian:Float!`, `idMasa:Float!`, `tanggalUjian:String` |
| `getRuangVisualisasiPemampatanRuangLokasiUjian` | ok | `idHasil:String!`, `idLokasiUjian:Int!`, `jamKe:Int!`, `tanggalUjian:String!` |
| `getSemesterBillingTertinggal` | template | — |
| `getSemesterMhsByNim` | template | `nim:String!` |
| `getSerbagunaBillingByMasa` | template | — |
| `getSerbagunaBillingByUpbjj` | template | — |
| `getSerbagunaDataPribadiPPS` | ok | `cursor:Int`, `idProgramStudi:Int`, `idUpbjj:Int`, `limit:Int`, `search:String!` |
| `getSerbagunaKunci` | ok | `payload:KunciSerbagunaKunciPayload!` |
| `getSingleBilling` | template | — |
| `getSinkronisasiNilaiData` | template | — |
| `getSipaDetail` | ok | `payload:cariMSipasPayload!` |
| `getSipasSerbaguna` | template | — |
| `getStatusAjuanRpl` | ok | `tahap:Int` |
| `getStatusAktifEvaluasiDataDiri` | ok | — |
| `getStatusAlihKredit` | template | — |
| `getStatusGuru` | template | — |
| `getStatusNilai` | template | — |
| `getStatusPraPemampatan` | template | `jobId:String!` |
| `getStatusRecord` | template | — |
| `getStatusRegistrasi` | template | — |
| `getStatusSpp` | template | — |
| `getStatusUjian` | template | — |
| `getStudentsActivity` | ok | `idActivity:Int!` |
| `getSumberDataMtk` | template | — |
| `getSumberDataSpp` | template | — |
| `getSupportedMessages` | ok | — |
| `getTahapTap` | ok | `payload:getTahapPayload!` |
| `getTanggalAvaliableRealokasiUjianMahasiswa` | template | — |
| `getTanggalAvaliableRealokasiUjianMahasiswaMasal` | ok | `idJenisRuang:Float!`, `idLokasiUjian:Float!` |
| `getTanggalPenataanRuangUjian` | ok | `idJenisRuang:Int!`, `idLokasiUjian:Int!`, `idMasa:Int!` |
| `GetTanggalUnvalidasiRuangUjian` | ok | `payload:TanggalUnvalidasiRuangUjianInput!` |
| `getTanggalValidasiMhsBaru` | template | — |
| `getTanggalValidasiMhsLama` | template | — |
| `getUnitPraPemampatan` | template | `input:PraPemampatanCakupanInput!` |
| `GetUnvalidasiRuangUjian` | ok | `payload:UnvalidasiRuangUjianInput!` |
| `GetUnvalidasiRuangUjianDetail` | ok | `payload:UnvalidasiRuangUjianDetailInput!` |
| `getUpbjj` | template | — |
| `getUpbjjPps` | ok | `idJenjang:Int!`, `idMasa:Int!` |
| `GetUpbjjValidasiSppMasal` | ok | — |
| `getVisualisasiPemampatanRuangLokasiUjian` | ok | `idHasil:String!` |
| `getWaktuUjian` | ok | — |
| `getWaktuValidasi` | ok | — |
| `getWaktuValidasiSanggahRPL` | ok | — |
| `GetWilayahUnvalidasiRuangUjian` | ok | — |
| `getZonaWaktu` | template | — |
| `grafikDaftarLaporanMediaMassa` | template | — |
| `grafikDaftarSmaAsal` | template | — |
| `grafikPerbandinganMediaMassa` | template | — |
| `grafikPerbandinganSmaAsal` | template | — |
| `infoAlihKreditBlokPikma` | ok | `idJenisAk:Int!`, `nim:String!`, `nomorSuratKeputusan:String!`, `tanggalSurat:String!` |
| `infoAlihKreditPerMtk` | template | — |
| `infoGradingSatu` | template | — |
| `infoHapusGrade` | template | — |
| `infoHapusScore` | template | — |
| `infoPembatalnAlihKredit` | template | — |
| `infoPembebasanProdi` | ok | — |
| `infoPolaJawaban` | template | — |
| `infoScoringSatu` | ok | `idMasa:Int!`, `idMatakuliah:Int!`, `nim:String!` |
| `infoTmpProsesIpkAsal` | ok | — |
| `isFromMasaExist` | ok | `masaAsal:String!` |
| `jadwalNpr` | ok | — |
| `JadwalUbahSkemaUjianV2` | ok | `nim:String!` |
| `jenisAlihKreditBlokPikma` | ok | — |
| `jenisSuo` | ok | — |
| `jenisUpbjj` | ok | — |
| `konversiData` | ok | — |
| `konversiDatad` | ok | — |
| `KuotaLokasiUjianUbahSkemaV2` | ok | `payload:KuotaLokasiUjianUoPayload!` |
| `KuotaSesiUjianUbahSkemaV2` | ok | `payload:KuotaSesiUjianPayload!` |
| `KuotaTanggalUjianUbahSkemaV2` | ok | `payload:KuotaTanggalUjianPayload!` |
| `listAlumniSmaAsal` | template | — |
| `listBatchLjuPendataanBatch` | template | — |
| `listBerkasPerolehan` | template | — |
| `listBerkasTransfer` | template | — |
| `listDaerahMediaMassa` | template | — |
| `listDaftarLaporanMediaMassa` | template | — |
| `listDaftarSmaAsal` | template | — |
| `ListDataValidasiSppMasal` | ok | — |
| `listDpsSerbaguna` | ok | `limit:Int`, `orderBy:DataPribadiFieldsEnum`, `search:String`, `skip:Int`, `sort:SortByEnum` |
| `listDpsSerbagunaPps` | ok | `idProgramStudi:Int`, `idUpbjj:Int`, `limit:Int`, `search:String`, `skip:Int` |
| `listJenisNilaiFormula` | ok | — |
| `listJenisProgramUpbjjPenyelenggara` | ok | — |
| `listKomposisiNilaiFormula` | ok | — |
| `listKonsolidasi` | ok | — |
| `ListKonsolidasiSecond` | ok | — |
| `listMandatoryPenalty` | ok | — |
| `listMasaAktivasiMasa` | ok | — |
| `listMasaKonsolidasi` | ok | — |
| `listMasaPendataanBatch` | ok | — |
| `listNegaraSerbaguna` | ok | — |
| `listPenataanRuang` | ok | `idMasa:Int`, `limit:Int`, `page:Int`, `search:String` |
| `listPerbandinganMediaMassa` | template | — |
| `listPerbandinganSmaAsal` | template | — |
| `listProdiIpkAsal` | ok | — |
| `listProdiPikmaSerbaguna` | ok | — |
| `listProgramStudiByJenisProgramUpbjjPenyelenggara` | ok | `idJenisProgram:Float!` |
| `listStatusDpSerbaguna` | ok | — |
| `listStatusNilai` | ok | — |
| `listUpbjjByPenyelenggara` | ok | — |
| `listUpbjjKonsolidasi` | ok | — |
| `listUpbjjPenyelenggaraSerbaguna` | template | — |
| `lokasiUo` | ok | — |
| `lovJenisBayar` | ok | — |
| `lovMTipeUpbjj` | ok | — |
| `masa` | ok | — |
| `masaAktif` | ok | — |
| `masaAktivasiKategoriGrade` | ok | — |
| `masaBatch` | ok | — |
| `masaGrade` | ok | — |
| `masaGradingPerMasa` | ok | — |
| `masaHapusLJU` | ok | — |
| `masaPolaJawaban` | ok | — |
| `masaScore` | ok | — |
| `masaSerbagunaKunci` | ok | — |
| `masterTarif` | ok | — |
| `masterTarifById` | template | — |
| `matakuliahAktivasiKategoriGrade` | ok | — |
| `matakuliahGradingSatu` | template | — |
| `matakuliahHapusGrade` | template | — |
| `matakuliahHapusScore` | template | — |
| `matakuliahLjuPerNim` | ok | `payload:MtkLjuPerNimPayload!` |
| `matakuliahPolaJawaban` | template | — |
| `matakuliahScoringSatu` | ok | `idMasa:Int!`, `nim:String!` |
| `matakuliahSerbagunaKunci` | ok | `payload:MtkSerbagunaKunciPayload!` |
| `mBank` | ok | — |
| `mhsValid` | ok | — |
| `MonitoringMitigasi` | ok | `cursor:String`, `kodeUpbjj:String`, `limit:Int`, `search:String` |
| `mStatusBilling` | ok | — |
| `naskahSerbagunaKunci` | ok | `payload:NaskahSerbagunaKunciPayload!` |
| `primaryDataMitigasiCursor` | ok | `cursor:String`, `kodeUpbjj:String`, `limit:Int`, `search:String` |
| `primaryReportingMitigasi` | ok | `cursor:String`, `kodeUpbjj:String`, `limit:Int`, `search:String` |
| `Query` | ok | — |
| `readDataVerifikasi` | ok | `idCmhs:Int!`, `isTahap3:Boolean` |
| `searchAccount` | ok | `email:String`, `nac:String` |
| `searchAccountPaidOff` | ok | `email:String`, `nim:String` |
| `searchAlihKreditBlok` | ok | `jenisAlihKredit:String!`, `nimBaru:String!`, `nimLama:String`, `nomorSk:String!`, `tanggalSurat:String!` |
| `SearchBelumValidasiPpg` | ok | `limit:Int!`, `search:String`, `skip:Int!` |
| `SearchBiaya` | ok | `limit:Int`, `search:String`, `skip:Int` |
| `searchDataBelumVerifikasi` | ok | `limit:Int`, `search:String`, `skip:Int`, `tahap:Float` |
| `searchDataSudahVerifikasi` | ok | `limit:Int`, `search:String`, `skip:Int`, `tahap:Float` |
| `searchDataValidasi` | ok | `limit:Int!`, `orderBy:DataPribadiSementaraFieldsEnum`, `search:String!`, `skip:Int!`, `sort:SortByEnum`, `tahap:Int` |
| `searchDisabilitas` | ok | — |
| `searchGroupsForChangeRole` | ok | — |
| `searchJenisProgram` | ok | — |
| `searchJurusanAsal` | ok | — |
| `searchLaporanBelumVerifikasi` | ok | `limit:Int`, `search:String`, `skip:Int`, `tahap:Float!` |
| `searchLaporanPembayaranPps` | ok | `idMasa:Int!`, `idUpbjj:Int`, `jenisPps:JenisProgramPps!`, `limit:Int`, `skip:Int`, `statusBayar:StatusBayar!` |
| `searchLaporanSudahVerifikasi` | ok | `limit:Int`, `search:String`, `skip:Int`, `tahap:Float!` |
| `searchMatakuliahTawar` | ok | `limit:Int`, `masa:String`, `orderBy:MtkTawarEnum`, `search:String`, `skip:Int`, `sort:SortByEnum` |
| `SearchMhsPaketTertinggal` | ok | `nobilling:String!` |
| `searchMtkkAlihKreditSatu` | ok | `payload:SearchMtkAlihKreditSatuInPayload!` |
| `searchMtkTransfer` | template | — |
| `SearchPengembalianUang` | ok | `payload:SearchPengembalianUangPayload!` |
| `searchProgramStudi` | ok | `filters:[ProgramStudiArgs!]` |
| `searchProsesTesPps` | ok | `filter:MainFilterEnum`, `search:String` |
| `searchStatusRecord` | ok | — |
| `searchStatusRegistrasi` | ok | — |
| `searchStatusSpp` | ok | — |
| `searchStatusValidasi` | ok | — |
| `SearchSudahValidasiPpg` | ok | `limit:Int!`, `search:String`, `skip:Int!` |
| `searchUpbjj` | ok | — |
| `searchUpbjjForChangeRole` | ok | — |
| `searchValidasiNimByFilter` | ok | `filter:MainFilterEnum`, `kategori:KategoriPencarian!`, `limit:Int`, `query:String!`, `skip:Int` |
| `serachMtkSerbagunaMtk` | ok | `payload:InputMtkSerbaguna1!` |
| `showSerbagunaDp` | template | — |
| `SkemaWilayahUjianUbahSkemaV2` | ok | `idWilayahUjian:Int!`, `nim:String!` |
| `status_bayar` | ok | — |
| `statusTarif` | ok | — |
| `statusTerbayar` | ok | — |
| `TanggalSesiUaopUbahSkemaV2` | ok | `payload:TanggalSesiUaopPayload!` |
| `validasiNonaktifBilling` | ok | `payload:SubmitBillingNonaktifSatuanPayload!` |
| `WilayahUjianUbahSkemaV2` | ok | `nim:String!` |

## Mutations

Not validated. Every one of these writes data, so sending one is a deliberate choice.

### kelulusan (27)

| Operation | Status | Variables |
|-----------|--------|-----------|
| `approveValidasiKelulusanPpg` | unverified | `idMasa:Int!`, `idMhs:[Float!]!` |
| `CreateDataPemadananYudisium` | unverified | — |
| `deleteDataPenundaan` | unverified | `id:Int!` |
| `entryDataPenundaan` | unverified | `idMhs:Int!`, `masa:String!`, `nomorSurat:String!`, `tanggalSurat:String!` |
| `EntryDropMataKuliah` | unverified | `payload:DropMatakuliahKelulusanPayload!` |
| `entryPembatalan` | unverified | `data:EntryDataPembatalan!`, `nim:String!` |
| `entryPenjaringanTAP` | unverified | `idProgramStudi:Int!`, `masa:String!`, `tahap:Int!` |
| `entryProsesPenjaringanTAP` | unverified | `idMasaKurikulum:Int!`, `idProgramStudi:Int!`, `masa:String!`, `nim:String!` |
| `entryUpdateIpkOtomatis` | unverified | `kodeProgramStudi:String!`, `masa:String!` |
| `hapusAntrianTranksripMassal` | unverified | — |
| `insert` | unverified | `idStatusValidasi:Int!`, `idTmp:Int!`, `nik:String!`, `nim:String!` |
| `PembatalanEntryYudisium` | unverified | `nim:String!` |
| `postEntryYudium` | unverified | `batchId:String!`, `datas:[ArgsEntryYudisium!]!`, `kodeProdi:String!`, `masa:String!`, `options:OptionsEntryYudisium` |
| `prosesPenjaringanUkPpg` | unverified | `idMasa:Int!`, `idProdiPpg:Int!` |
| `prosesPenjaringanYudisiumPpg` | unverified | `idMasa:Int!`, `idProdiPpg:Int!` |
| `prosesSkRektorPpg` | unverified | `idMasa:Int!`, `idMhs:Int`, `idProdi:Int`, `namaPejabat:String`, `nomorSk:String!`, `periodeWisuda:String`, `tahap:Int!`, `tanggalSk:String` |
| `rejectValidasiKelulusanPpg` | unverified | `idMasa:Int!`, `idMhs:[Float!]!` |
| `removeDataIpkMasal` | unverified | `id:Int!` |
| `removeDataYudisium` | unverified | `id:Int!` |
| `saveDataPenjaringan1on1` | unverified | — |
| `simpanAntrianTranskripMassal` | unverified | `payload:TranskripMassalPayload!` |
| `svPenjaringanOtomatis` | unverified | `kodeJenisProgramStudi:String!`, `kodeProgramStudi:String!`, `masa:String!` |
| `updateDataPribadiYudisium` | unverified | `data:UpdateDataPribadi!` |
| `updateIpk1_1` | unverified | `nim:String!` |
| `updateIpkMasalAllProdi` | unverified | `masa:String!` |
| `updateIpPpg` | unverified | `idMasa:Int!`, `idProdiPpg:Int!` |
| `updateValidasiYudisium` | unverified | — |

### srs (404)

| Operation | Status | Variables |
|-----------|--------|-----------|
| `addContribution` | unverified | `contribution:CreateContributionPayload!` |
| `addMasterKategoriSipas` | unverified | `idStatusAktif:Float!`, `kodeSipas:String!`, `namaSipas:String!` |
| `addMasterTipeTarif` | unverified | `payload:MTipeTarifPayload!` |
| `addMKonversiStatus` | unverified | `idJenisTarif:Float!`, `idKomposisiNilai:Float!`, `idMasa:Float!` |
| `aktifSerbagunaMtk` | unverified | `payload:InputMtkSerbaguna4!` |
| `aktivasiBillingByMasa` | unverified | — |
| `AnalyzeBerkasVervalAi` | unverified | `idCmhs:Int!` |
| `BackFromValidasiPpg` | unverified | `idMhs:Int!` |
| `batalkanPemampatanRuangLokasiUjian` | unverified | `idHasil:String!` |
| `batalkanPraPemampatan` | unverified | `jobId:String!` |
| `changeOwnRole` | unverified | `idGroup:Int`, `kodeUpbjj:String`, `removeKodeUpbjj:Boolean` |
| `checkTransferData` | unverified | — |
| `create` | unverified | `payload:MasterGelarInput!` |
| `createActivityInsider` | unverified | `activity:CreateActivityPayload!` |
| `createAgama` | unverified | `payload:AgamaPayload!` |
| `createAlamatKirimBa` | unverified | — |
| `createBatalProsesVerval` | unverified | `nac:String!` |
| `createBeasiswa` | unverified | `data:BeasiswaPayload!` |
| `createBilling` | unverified | `data:[BillingSuoArgs!]!`, `idJenisSuo:Float!`, `idMasaRegistrasi:Float!`, `nim:String!`, `totalSks:Float!` |
| `createBillingPembayaranSte` | unverified | `payload:BillingPembayaranStePayload!` |
| `createBillingTertinggal` | unverified | — |
| `createBukaTutupRegistrasi` | unverified | `data:BukaTutupPayload!` |
| `CreateDataKalenderAkademik` | unverified | `kodeJenisProgram:String!`, `masa:String!` |
| `createFakultas` | unverified | `data:FakultasCreatePayload!` |
| `createGagalVerifikasiValidasiDp` | unverified | `idCmhs:Int!`, `validasiBerkas:[ValidasiBerkasList!]` |
| `createJenisKelamin` | unverified | `data:MasterPayload!` |
| `createJenisNilai` | unverified | `data:JenisNilaiCreatePayload!` |
| `createJenisUjian` | unverified | `data:JenisUjianCreatePayload!` |
| `createKabko` | unverified | `data:KabkoPayload!` |
| `createKewarganegaraan` | unverified | `data:MasterPayload!` |
| `createMasa` | unverified | `data:CreateMasaPayload!` |
| `createMasterGelarProdi` | unverified | `payload:MasterGelarProdiPayload!` |
| `createMasterLayananSipas` | unverified | — |
| `createMasterPokjarUpbjj` | unverified | — |
| `createMasterSipas` | unverified | `payload:MasterSipasPayload!` |
| `createMasterSipasMahasiswa` | unverified | — |
| `createMasterStatusAkhir` | unverified | `data:masterStatusAkhirCreatePayload!` |
| `createMasterTarif` | unverified | — |
| `createMatakuliahTawar` | unverified | `data:BaseMtkTawarInput!` |
| `createMessage` | unverified | `message:String!`, `name:String!` |
| `createPenataanBlokMtkAlumni` | unverified | `payload:PenataanBlokMtkAlumniCreatePayload!` |
| `createPenataanBlokMtkKerjasama` | unverified | `payload:PenataanBlokMtkKerjasamaCreatePayload!` |
| `createPenataanRuang` | unverified | `payload:CreatePenataanRuangInput!` |
| `createPenataanRuangUjian` | unverified | — |
| `createPenataanSipas` | unverified | `data:CreatePenataanSipasInput!` |
| `createPenataanTanggalUjian` | unverified | `payload:CreatePenataanTanggalUjianPayload!` |
| `createPenilaianAkpmm` | unverified | `idCmhs:Int!`, `penilaian:[PenilaianList!]` |
| `createPos` | unverified | `data:PosPayload!` |
| `createProgramStudi` | unverified | `data:masterProgramStudiCreatePayload!` |
| `createProvinsi` | unverified | `data:ProvinsiPayload!` |
| `createPulau` | unverified | `data:PulauPayload!` |
| `createRegistrasiDp` | unverified | `data:RegistrasiDpCreatePayload!` |
| `createStatusDp` | unverified | `data:StatusDpPayload!` |
| `createStatusGuru` | unverified | `data:StatusGuruPayload!` |
| `createStatusKawin` | unverified | `data:MasterPayload!` |
| `createStatusKerja` | unverified | `data:StatusKerjaPayload!` |
| `createStatusNilai` | unverified | `data:StatusNilaiCreatePayload!` |
| `createStatusRecord` | unverified | `data:StatusRecordPayload!` |
| `createStatusRegistrasi` | unverified | `data:StatusRegistrasiPayload!` |
| `createStatusSpp` | unverified | `data:StatusSppPayload!` |
| `createStatusUjian` | unverified | `data:StatusUjianCreatePayload!` |
| `createStatusValidasi` | unverified | `data:StatusValidasiDpPayload!` |
| `createSumberDataMtk` | unverified | `data:SumberDataMtkPayload!` |
| `createSumberDataSpp` | unverified | `data:SumberDataSppPayload!` |
| `createSumberInformasi` | unverified | `data:SumberInformasiPayload!` |
| `CreateTarifMtkUlang` | unverified | `createTarifMtkUlangInput:CreateTarifMtkUlangInput!` |
| `createTestMasukUo` | unverified | `nac:String!`, `payload:[UoTmtInput!]!` |
| `createTingkatMengajar` | unverified | `data:TingkatMengajarPayload!` |
| `createTujuanMasuk` | unverified | `data:TujuanMasukPayload!` |
| `createUpbjj` | unverified | `data:UpbjjPayload!` |
| `createValidasiKelulusanRpl` | unverified | `idCmhs:Int!`, `idStatusAjuanRpl:Int!`, `keteranganValidasi:String`, `validasiBerkas:[ValidasiBerkasList!]` |
| `createValidasiKelulusanRplTahap3` | unverified | `idCmhs:Int!`, `idStatusAjuanRpl:Int!`, `keteranganValidasi:String`, `validasiBerkas:[ValidasiBerkasList!]` |
| `CreateVerifikasiValidasiDp` | unverified | `idCmhs:Int!`, `validasiBerkas:[ValidasiBerkasList!]` |
| `createVote` | unverified | `vote:CreateVotePayload!` |
| `createYudisiumLawas` | unverified | `payload:CreateYudisiumLawasInput!` |
| `createZonaWaktu` | unverified | `data:ZonaWaktuPayload!` |
| `delete` | unverified | — |
| `deleteAgendaMahasiswa` | unverified | `id:Int!` |
| `deleteAlamatKirimBa` | unverified | — |
| `deleteAllJadwalUjianPps` | unverified | `nac:String!` |
| `deleteBilling` | unverified | — |
| `deleteBillingSuo` | unverified | — |
| `deleteDataMatakuliah` | unverified | `id:Int!` |
| `deleteDataPendidikanAkhir` | unverified | — |
| `deleteDetailEvaluasiDataDiri` | unverified | — |
| `deleteEvaluasiDataDiri` | unverified | — |
| `deleteJadwalUjianPps` | unverified | `id:Int!` |
| `deleteKonversiStatus` | unverified | `id:Float!` |
| `DeleteMasterBiaya` | unverified | — |
| `deleteMasterKategoriSipas` | unverified | `id:Float!` |
| `deleteMasterLayananSipas` | unverified | — |
| `deleteMasterSipas` | unverified | `id:Int!` |
| `deleteMasterSipasMahasiswa` | unverified | — |
| `deleteMasterTarifSipas` | unverified | — |
| `deleteMasterTipeTarif` | unverified | `id:Float!` |
| `deleteMtkTransfer` | unverified | — |
| `deleteNilaiAngka` | unverified | — |
| `deletePaidOffStudentAccount` | unverified | `email:String`, `id_cmhs:Int`, `nac:String` |
| `deletePenataanRuang` | unverified | — |
| `deletePenataanRuangUjian` | unverified | — |
| `deletePenataanSemester` | unverified | — |
| `deleteStudentAccountV2` | unverified | `email:String!`, `idUsers:Int!`, `nac:String!` |
| `deleteTarifNonSipas` | unverified | — |
| `deleteYudisiumLawas` | unverified | `id:Int!` |
| `delMtk` | unverified | — |
| `delProdiPenyelenggara` | unverified | — |
| `dropBillingGantiSkema` | unverified | `id:Int!` |
| `dropBillingPembayaranSte` | unverified | — |
| `DropBillingPindahSkemaV2` | unverified | `payload:DropBillingPindahSkemaV2Payload!` |
| `dropBillingPps` | unverified | — |
| `dropBillingRemedialUo` | unverified | `id:Int!` |
| `dropBillingSipas` | unverified | — |
| `dropSerbagunaMtk` | unverified | `payload:InputMtkSerbaguna3!` |
| `editBilling` | unverified | — |
| `editData` | unverified | `id:Float!`, `payload:MasterTAkreditasInput!` |
| `editLju` | unverified | `payload:EditLjuPayload!` |
| `editMasterKategoriSipas` | unverified | `id:Float!`, `idStatusAktif:Float!`, `kodeSipas:String!`, `namaSipas:String!` |
| `editMasterTipeTarif` | unverified | `payload:MTipeTarifPayload!` |
| `entryNilaiTapm` | unverified | `payload:EntryNilaiTapmPayload!` |
| `GagalValidasiPpg` | unverified | `berkas:[InputBerkasPpg!]!`, `idMhs:Int!` |
| `gagalVerifikasiTahap1Pps` | unverified | `berkas:[InputBerkas!]!`, `idCmhs:Int!`, `keteranganValidasi:String!` |
| `gagalVerifikasiTahap2Pps` | unverified | `berkas:[InputBerkas!]!`, `idCmhs:Int!`, `keteranganValidasi:String!` |
| `gagalVerifikasiTahap3Pps` | unverified | `berkas:[InputBerkas!]!`, `idCmhs:Int!`, `keteranganValidasi:String!` |
| `generateNim` | unverified | — |
| `hapusAlihkreditPerMtk` | unverified | `idMatakuliah:Int!`, `idMhs:Int!`, `nomorSuratAk:String!` |
| `hapusData` | unverified | — |
| `hapusEntryBeasiswa` | unverified | `idMahasiswa:Float!`, `masa:String!` |
| `hapusFormulaGrade` | unverified | — |
| `hapusKeyinKategoriGrade` | unverified | — |
| `HapusMasaKurikulum` | unverified | `id:Float!` |
| `hapusMatakuliahPerolehan` | unverified | `payload:DeleteMtkPayloadPerolehan!` |
| `hapusRegMbkm` | unverified | `payload:MbkmHapusRegPayload!` |
| `hapusUpbjjPenyelenggara` | unverified | `id:Float!` |
| `id` | unverified | — |
| `inputData` | unverified | — |
| `insertDataMatakuliah` | unverified | `id:Int!`, `idJenisMatakuliah:Int!`, `idProgramStudi:Int!`, `idWaktuUjian:Int!`, `kodeMatakuliah:String!`, `namaMatakuliah:String!`, `sks:Int!`, `statusAktif:Int!` |
| `insertPenataanSemester` | unverified | — |
| `insertPenjadwalanTestMasuk` | unverified | `form:[InsertJadwalSuo!]!` |
| `insertTransferData` | unverified | — |
| `insertUpdateEntryBeasiswaPks` | unverified | `payload:TambahEntryBeasiswaPksPayload!` |
| `insertUpdateEntryBeasiswaSk` | unverified | `payload:TambahEntryBeasiswaSkPayload!` |
| `kadaluarsaBillingByMasa` | unverified | — |
| `keputusanValidasiALamatPengirim` | unverified | — |
| `kirimsMasterTarifNonSipas` | unverified | `datas:[TarifNonSipasInput!]!` |
| `KirimTarifSipas` | unverified | `payload:KirimTarifSipasPayload!` |
| `konfirmasiAlamatKirimBa` | unverified | — |
| `kurangAlokasiNim` | unverified | — |
| `loginUser` | unverified | `user:LoginPayload!` |
| `LulusValidasiPpg` | unverified | `idMhs:Int!` |
| `pembatalanRpl` | unverified | `payload:PemabatalanRplPayload!` |
| `pembebasanAlihkreditFkip` | unverified | `payload:PembebasanAlihkreditPerMtFkipkPayload!` |
| `pembebasanAlihkreditNew` | unverified | `payload:PembebasanAlihkreditPerMtkPayload!` |
| `pembebasanAlihkreditPerMtk` | unverified | `idMhs:Int!`, `nomorSuratAk:String!` |
| `permanentDelPenataanBlokMtkAlumni` | unverified | — |
| `permanentDelPenataanBlokMtkKerjasama` | unverified | — |
| `proccessSikronisasiData` | unverified | — |
| `prosesAlihKreditBlok` | unverified | `jenisAlihKredit:String!`, `nimBaru:String!`, `nimLama:String`, `nomorSk:String!`, `semester:Float`, `tanggalSurat:String!` |
| `prosesFlaggingMouBeasiswa` | unverified | — |
| `prosesG0G4` | unverified | `idMasa:Int!`, `idUpbjj:Int`, `nim:String` |
| `prosesKonsolidasi` | unverified | `idMasa:Int!`, `idUpbjj:Int`, `nim:String`, `statusEksekusi:Int` |
| `prosesPemampatanLokasiAsal` | unverified | `input:PemampatanRelokasiInput!` |
| `prosesPemampatanRuangLokasiUjian` | unverified | `payload:ProsesPemampatanPayload!` |
| `prosesPembatalanPembebasanSemester` | unverified | `nim:String!` |
| `prosesPembebasanSemester` | unverified | `nim:String!` |
| `prosesPraPemampatan` | unverified | `input:PraPemampatanCakupanInput!`, `mode:String!` |
| `prosesRealokasiUjianMahasiswa` | unverified | `payload:BookingRealokasiUjianMahasiswaInputPayload!` |
| `prosesRealokasiUjianMahasiswaMasal` | unverified | `idJenisRuang:Float`, `idLokasiUjianBaru:Float!`, `idLokasiUjianLama:Float!`, `idMasa:Float!`, `ruanganBaru:Float`, `ruanganLama:Float`, `tanggalUjianBaru:String`, `tanggalUjianLama:String` |
| `prosesRplIpkAsal` | unverified | `idProgramStudi:Int!`, `statusGenerateMinimal:Int!` |
| `prosesScoringSatu` | unverified | `idMasa:Int!`, `idMatakuliah:Int!`, `nim:String!` |
| `prosesSkDekanRektor` | unverified | — |
| `RecordInfoMahasiswaSearchHistory` | unverified | `payload:RecordInfoMahasiswaSearchHistoryInput!` |
| `registrasiTuton` | unverified | — |
| `remove` | unverified | — |
| `removeJadwalTestMasuk` | unverified | `keyId:Int!` |
| `RemoveTarifMtkUlang` | unverified | `removeTarifMtkUlangId:Int!` |
| `RequestLoginAsStudent` | unverified | `studentEmail:String!` |
| `requestResetPasswordEmail` | unverified | `email:String!` |
| `reRegisterBillingPending` | unverified | `payload:RegisterBillingPendingPayload!` |
| `resetPassword` | unverified | `password:String!`, `passwordConfirmation:String!` |
| `resetPasswordEmail` | unverified | — |
| `resetRplIpkAsal` | unverified | — |
| `revertStatusVerifikasi` | unverified | `idCmhs:Int!` |
| `saveBillingSTE` | unverified | — |
| `saveNonSipasToSipas` | unverified | — |
| `savePendaftaranMahasiswaSipas` | unverified | `payload:InputPendaftaranMahasiswaSipas!` |
| `saveSerbagunaPaket` | unverified | — |
| `simpanAktivasiBilling` | unverified | `payload:SimpanAktivasiBillingPayload!` |
| `simpangDaftarD20an` | unverified | `payload:DaftarD20anPayload!` |
| `simpanKeyinKategoriGrade` | unverified | `payload:keyInPayload!` |
| `simpanMbkm` | unverified | `payload:InsertMbkmPayload!` |
| `simpanMtk` | unverified | — |
| `simpanPengajuanMbkmNonperkuliahan` | unverified | `payload:InsertPengajuanMbkmPayload!` |
| `simpanPenjadwalan` | unverified | `form:SimpanPenjadwalanPayload!` |
| `SimpanPindahSkemaUjianV2` | unverified | `payload:PindahSkemaUjianV2Payload!` |
| `simpanPpsPaket` | unverified | `payload:PpsPayload!` |
| `simpanPpsUjul` | unverified | `payload:InsertUjulPpsPayload!` |
| `simpanSerbagunaLju` | unverified | `payload:simpanInfoSerbagunaLjuPayload!` |
| `simpanSerbagunaMtk` | unverified | `payload:InputMtkSerbaguna2!` |
| `simpanSipasPaket` | unverified | `payload:PaketPayload!` |
| `simpanSipasUjul` | unverified | `payload:UjulPayload!` |
| `SimpanSipasUjulTap` | unverified | `payload:UjulPayload!` |
| `simpanValidasiBillingAop` | unverified | `payload:SimpanValidasiBillingAopPayload!` |
| `simpanValidasiFakultas` | unverified | `payload:ValidasiFakultasMbkmPayload!` |
| `softDelete` | unverified | — |
| `softDeleteAgama` | unverified | — |
| `softDeleteBeasiswa` | unverified | — |
| `softDeleteFakultas` | unverified | — |
| `softDeleteJenisKelamin` | unverified | — |
| `softDeleteJenisNilai` | unverified | — |
| `softDeleteJenisUjian` | unverified | — |
| `softDeleteKabko` | unverified | — |
| `softDeleteKewarganegaraan` | unverified | — |
| `softDeleteMasa` | unverified | — |
| `softDeleteMasterPokjarUpbjj` | unverified | — |
| `softDeleteMasterWilayahUjian` | unverified | — |
| `softDeleteMatakuliahTawar` | unverified | `id:Int!` |
| `softDeletePos` | unverified | — |
| `softDeleteProgramStudi` | unverified | — |
| `softDeleteProvinsi` | unverified | — |
| `softDeletePulau` | unverified | — |
| `softDeleteStatusDp` | unverified | — |
| `softDeleteStatusGuru` | unverified | — |
| `softDeleteStatusKawin` | unverified | — |
| `softDeleteStatusKerja` | unverified | — |
| `softDeleteStatusNilai` | unverified | — |
| `softDeleteStatusRecord` | unverified | — |
| `softDeleteStatusRegistrasi` | unverified | — |
| `softDeleteStatusSpp` | unverified | — |
| `softDeleteStatusUjian` | unverified | — |
| `softDeleteStatusValidasi` | unverified | — |
| `softDeleteSumberDataMtk` | unverified | — |
| `softDeleteSumberDataSpp` | unverified | — |
| `softDeleteSumberInformasi` | unverified | — |
| `softDeleteTingkatMengajar` | unverified | — |
| `softDeleteTujuanMasuk` | unverified | — |
| `softDeleteUpbjj` | unverified | — |
| `softDeleteZonaWaktu` | unverified | — |
| `softMasterStatusAkhir` | unverified | — |
| `softRemoveMasterTarif` | unverified | — |
| `softRemovePenataanSipas` | unverified | — |
| `startBulkAiValidationBelumValidasi` | unverified | — |
| `stopBulkAiValidation` | unverified | `jobId:String!` |
| `SubmitAkBlokPikma` | unverified | `idJenisAlihKredit:Int!`, `nim:String!`, `nomorSuratAlihKredit:String!`, `tanggalSurat:String!` |
| `submitAktivasiBatch` | unverified | `batchJawaban:String!`, `idJenisProgram:Int!`, `idMasa:Int!`, `statusAktivasi:Int!`, `statusSkoring:Int!` |
| `submitAktivasiKunci` | unverified | `idMasa:Int!`, `idMatakuliah:Int!`, `kodeNaskah:String!`, `statusAktivasi:Int!`, `statusKunci:Int!`, `statusSkoring:Int!` |
| `submitAlihkreditPerMtk` | unverified | `payload:SubmitAlihkreditPerMtkPayload!` |
| `submitApprovalInsider` | unverified | `idMhs:Int!` |
| `submitAssesmentEvaluasi` | unverified | `payload:SubmitProsesAssesmentPayload!` |
| `submitAssesmentEvaluasiPerolehan` | unverified | `payload:SubmitAkPerolehanPayload!` |
| `submitAssesmentEvaluasiPerolehanFkip` | unverified | `payload:SubmitAkPerolehanPayload!` |
| `submitBackProses` | unverified | `payload:SubmitBackProsesPayload!` |
| `SubmitBerkasAlihKredit` | unverified | — |
| `SubmitBerkasWajib` | unverified | — |
| `SubmitBillingNonAktifMasal` | unverified | `payload:SubmitBillingNonaktifMasalPayload!` |
| `SubmitBillingNonAktifSatuan` | unverified | `payload:SubmitBillingNonaktifSatuanPayload!` |
| `submitDataPendidikanAkhir` | unverified | `data:SubmitPendidikanAkhirPayload!` |
| `submitDiterima` | unverified | `payload:SubmitStatusPayload!` |
| `submitDitolak` | unverified | `payload:SubmitStatusPayload!` |
| `submitEntryIpkAsal` | unverified | `payload:SubmitEntryIpkAsalPayload!` |
| `submitGrading` | unverified | — |
| `submitGradingPermasa` | unverified | `payload:SubmitGradingPerMasaPayload!` |
| `submitHapusBatch` | unverified | `batchJawaban:String!`, `idMasa:Int!` |
| `submitHapusGrade` | unverified | `payload:SubmitHapusGradePayload!` |
| `submitHapusScore` | unverified | `payload:SubmitHapusScorePayload!` |
| `submitKategoriGrade` | unverified | `payload:SubmitAktivasiKategoriGradePayload!` |
| `submitLjuPerNim` | unverified | `payload:SubmitLjuPerNimPayload!` |
| `submitMassalAktivasiKunci` | unverified | — |
| `submitMitigasiData` | unverified | `payload:SubmitMitigasiDataPayload!` |
| `submitPembatalanAlihkreditPerMtk` | unverified | `payload:SubmitPembatalanAlihkreditPerMtkPayload!` |
| `submitPembatalanAlihkreditPerMtkAll` | unverified | `payload:SubmitPembatalanAlihkreditPerMtkAllPayload!` |
| `submitPembebasanProdi` | unverified | — |
| `submitPembebasanS1Perpus` | unverified | — |
| `SubmitPengembalianUang` | unverified | `alasan:String!`, `noBiliing:String!`, `noSurat:String!` |
| `submitPenjaringanTap` | unverified | `payload:SubmitPenjaringanTapPayload!` |
| `submitPerubahanSkemaUjian` | unverified | `kategori:String`, `nim:String!`, `payload:[PayloadUbahSkema!]!` |
| `submitPolaJawaban` | unverified | `payload:SubmitPolaJawabanPayload!` |
| `submitRegistrasiDpKeVerval` | unverified | `idCmhs:Int!` |
| `submitRegMtkNp` | unverified | `payload:SubmitRegistrasiMtkPayload!` |
| `submitRegMtkNpDown` | unverified | `payload:SubmitRegistrasiMtkPayload!` |
| `submitRegMtkNpTapKurba` | unverified | `payload:SubmitRegistrasiMtkPayload!` |
| `submitRemedialUo` | unverified | `idsMatakuliah:[Int!]!`, `nim:String!` |
| `submitRplTransfer` | unverified | `payload:SubmitAkTransferPayload!` |
| `submitSerbagunaKunci` | unverified | `payload:SubmitSerbagunaKunciPayload!` |
| `submitSerbagunaSkemaRpl` | unverified | `payload:serbagunaSkemaRplPayload!` |
| `submitSususalPerolehan` | unverified | `payload:submitSususalPerolehanPayload!` |
| `submitTransferNilaiSuo` | unverified | — |
| `submitTransferNilaiThe` | unverified | — |
| `submitTransferNilaiTrtk` | unverified | `payload:SubmitTransferNilaiTrtkPayload!` |
| `SubmitValidasiMtkSppSatuan` | unverified | `masa:String!`, `nim:String!` |
| `submitValidasiSppMasal` | unverified | `allUpbjj:Int!`, `idUpbjj:Int!`, `masa:String!` |
| `suksesVerifikasiTahap1Pps` | unverified | `idCmhs:Int` |
| `suksesVerifikasiTahap2Pps` | unverified | `idCmhs:Int` |
| `suksesVerifikasiTahap3Pps` | unverified | `idCmhs:Int` |
| `tambahAlokasiNim` | unverified | — |
| `tambahAlokasiNimSemuaUpbjj` | unverified | — |
| `tambahData` | unverified | `payload:MasterTAkreditasInput!` |
| `tambahFormulaGrade` | unverified | `payload:dataFormulaGradePayload!` |
| `tambahFormulaStatusNilai` | unverified | `payload:dataFormulaStatusNilaiPayload!` |
| `tambahFormulaStatusUjian` | unverified | `payload:dataFormulaStatusUjianPayload!` |
| `tambahMasaKurikulum` | unverified | `idProgramStudi:Int!`, `keterangan:String`, `masaKurikulum:String!`, `masaRegistrasiAwal:String!` |
| `tambahUbahPokjarInfoMhs` | unverified | — |
| `tambahUpbjjPenyelenggara` | unverified | `idProgramStudi:Int!`, `idUpbjj:Int!`, `kuota:Int!`, `masa:String!`, `statusAktif:Int!` |
| `tandaiCetakPemampatanRuangLokasiUjian` | unverified | `idHasil:String!` |
| `tombolKembaliValidasiV3` | unverified | — |
| `transferFormulaPhu` | unverified | `dariMasa:String`, `keMasa:String`, `kodeFormula:[String!]` |
| `transferKategoriGrade` | unverified | `masaAsal:String!`, `masaTujuan:String!` |
| `transferKurikulum` | unverified | — |
| `transferNilaiInbound` | unverified | `payload:TransferNilaiInboundPayload!` |
| `transferNilaiInboundSatuan` | unverified | `payload:TransferNilaiInboundSatuanPayload!` |
| `transferNilaiOu1_1` | unverified | `payload:SubmitTransferNilaiUo_1!` |
| `transfresNilaiThe1_1` | unverified | `payload:SubmitTransferNilaiThe1_1!` |
| `ubahFormulaGrade` | unverified | `payload:dataFormulaGradePayload!` |
| `ubahFormulaStatusNilai` | unverified | `payload:dataFormulaStatusNilaiPayload!` |
| `ubahFormulaStatusUjian` | unverified | `payload:dataFormulaStatusUjianPayload!` |
| `ubahJenisLayananSipas` | unverified | — |
| `ubahLayananSipasToNonsipas` | unverified | — |
| `ubahMasaKurikulum` | unverified | `id:Int!`, `keterangan:String`, `masaKurikulum:String!` |
| `ubahTpuMahasiswa` | unverified | `data:UbahTpuPayload!` |
| `ubahUpbjjPenyelenggara` | unverified | `id:Int!`, `kuota:Int!`, `statusAktif:Int!` |
| `unknown` | unverified | — |
| `unvalidasiBillingAop` | unverified | `idValidasiAop:Int!`, `keterangan:String!` |
| `UnvalidasiRuangUjian` | unverified | `payload:ProcessUnvalidasiRuangUjianDetailInput!` |
| `updataMasterGelar` | unverified | `id:Float!`, `payload:MasterGelarInput!` |
| `updataPendidikanAkhir` | unverified | `data:UpdatePendidikanAkhirPayload!` |
| `update` | unverified | `data:Update`, `id:Int!` |
| `updateAgama` | unverified | `id:Int!`, `payload:AgamaPayload!` |
| `updateAktivasiMasa` | unverified | `idJenisProgram:Int!`, `idMasa:Int!`, `statusAktivasi:Int!` |
| `updateAlamatKirimBa` | unverified | — |
| `updateAllDps` | unverified | `data:SerbagunaDpsUpdatePayload!` |
| `UpdateBackProsesSanggah` | unverified | — |
| `updateBeasiswa` | unverified | `data:BeasiswaPayload!`, `id:Int!` |
| `updateBilling11` | unverified | `idBank:Float`, `idBilling:Float!`, `idStatusBilling:Float!`, `keterangan:String`, `kodeStatusTerbayar:String!`, `tglBayar:String` |
| `updateBukaTutupRegistrasi` | unverified | — |
| `updateDataPribadiMhsPpg` | unverified | `idDataPribadiPpg:Int!`, `payload:DataPribadiPpgPyaload` |
| `updateDetailEvaluasiDataDiri` | unverified | `payload:DetailEvaluasiDataDiriPayload!` |
| `updateDetailHariLiburUjian` | unverified | `payload:UpdateDetailHariLiburUjianPayload!` |
| `updateDpInfoKontak` | unverified | `data:UpdateDpInfoKontakPayload!` |
| `updateDpLulusan` | unverified | `idDp:Int!`, `idJenisKelamin:Int!`, `idNegara:Int`, `idStatusDp:Int`, `idStatusKewarganegaraan:Int!`, `namaIbuKandung:String!`, `namaMahasiswa:String!`, `nik:String`, `nomorPassport:String`, `tanggalLahirMahasiswa:String!`, `tempatLahirMahasiswa:String!` |
| `updateDpsPps` | unverified | `dps:DpSementaraPayload!`, `dpsInfoGuru:DpSementaraInfoGuru`, `dpsInfoKontak:DpSementaraInfoKontak!`, `dpsInfoPdAkhir:DpSementaraInfoPdAkhir`, `dpsInfoTambahan:DpSementaraInfoTambahan!`, `dpsInfoUt:DpSementaraInfoUt!`, `idCmhs:Float!` |
| `updateDropBilling` | unverified | `payload:DropBillingInPayload!` |
| `updateEmailAktif` | unverified | `data:UpdateEmailPayload!` |
| `updateFakultas` | unverified | `data:FakultasUpdatePayload!`, `id:Int!` |
| `updateHukumanAdministrasi` | unverified | `idMasa:Int!`, `idMataKuliah:Int!`, `idStatusUjian:Int!`, `nim:String!` |
| `updateHukumanJoki` | unverified | `idMasa:Int`, `idStatusNilai:Int`, `nim:String` |
| `updateJawabanLju` | unverified | — |
| `updateJenisKelamin` | unverified | `data:MasterPayload!`, `id:Int!` |
| `updateJenisNilai` | unverified | `data:JenisNilaiUpdatePayload!`, `id:Int!` |
| `updateJenisUjian` | unverified | `data:JenisUjianUpdatePayload!`, `id:Int!` |
| `updateKabko` | unverified | `data:KabkoPayload!`, `id:Int!` |
| `updateKapasitas` | unverified | `payload:UpdateKapasitasPayload!` |
| `updateKapasitasTestMasuk` | unverified | `kapasitas:Int!`, `keyId:Int!` |
| `updateKewarganegaraan` | unverified | `data:MasterPayload!`, `id:Int!` |
| `updateMasa` | unverified | `data:UpdateMasaPayload!`, `id:Int!` |
| `updateMasterGelarProdi` | unverified | `id:Float!`, `payload:MasterGelarProdiPayload!` |
| `updateMasterLayananSipas` | unverified | — |
| `updateMasterPokjarUpbjj` | unverified | `data:masterPokjarUpbjjCreatePayload!`, `id:Int!` |
| `updateMasterSipas` | unverified | `id:Int!`, `payload:MasterSipasPayload!` |
| `updateMasterSipasMahasiswa` | unverified | — |
| `updateMasterStatusAkhir` | unverified | `data:masterStatusAkhirCreatePayload!`, `id:Int!` |
| `updateMasterTarif` | unverified | — |
| `updateMasterWilayahUjian` | unverified | `data:masterWilayahUjianCreatePayload!`, `id:Int!` |
| `updateMatakuliahTawar` | unverified | `data:MatakuliahTawarUpdatePayload!`, `id:Int!` |
| `updateMKonversiStatus` | unverified | `idJenisTarif:Float!`, `idKomposisiNilai:Float!`, `idKonversiStatus:Float!`, `idMasa:Float!` |
| `updatePenataanRuang` | unverified | — |
| `updatePenataanRuangUjian` | unverified | — |
| `updatePenataanSemester` | unverified | — |
| `updatePenataanSipas` | unverified | `data:UpdatePenataanSipasInput!` |
| `updatePenataanTanggalUjian` | unverified | `payload:UpdatePenataanTanggalUjianPayload!` |
| `updatePos` | unverified | `data:PosPayload!`, `id:Int!` |
| `updateProgramStudi` | unverified | `data:masterProgramStudiCreatePayload!`, `id:Int!` |
| `updateProgramStudiAsal` | unverified | `id:Int!`, `payload:ProgramStudiAsalInput!` |
| `updateProvinsi` | unverified | `data:ProvinsiPayload!`, `id:Int!` |
| `updatePulau` | unverified | `data:PulauPayload!`, `id:Int!` |
| `updateSerbagunaDp` | unverified | `data:UpdateSerbagunaPayload!` |
| `updateSerbagunaDpRpl` | unverified | `data:UpdateSerbagunaRplPayload!` |
| `updateStatusAlihKreditMahasiswa` | unverified | — |
| `updateStatusBillingBeasiswa` | unverified | — |
| `updateStatusDp` | unverified | `data:StatusDpPayload!`, `id:Int!` |
| `updateStatusGuru` | unverified | `data:StatusGuruPayload!`, `id:Int!` |
| `updateStatusKawin` | unverified | `data:MasterPayload!`, `id:Int!` |
| `updateStatusKerja` | unverified | `data:StatusKerjaPayload!`, `id:Int!` |
| `UpdateStatusLulus` | unverified | `idCmhs:Int!`, `kegiatan:String!`, `nilai:Int`, `statusLulus:Int!`, `tahap:Int` |
| `updateStatusNilai` | unverified | `data:statusNilaiUpdatePayload!`, `id:Int!` |
| `updateStatusRecord` | unverified | `data:StatusRecordPayload!`, `id:Int!` |
| `updateStatusRegistrasi` | unverified | `data:StatusRegistrasiPayload!`, `id:Int!` |
| `updateStatusSanggah` | unverified | `payload:UpdateAjuanSanggahPayload!` |
| `updateStatusSpp` | unverified | `data:StatusSppPayload!`, `id:Int!` |
| `UpdateStatusTarifSipasBulk` | unverified | `payload:UpdateStatusTarifSipasBulkPayload!` |
| `updateStatusUjian` | unverified | `data:StatusUjianUpdatePayload!`, `id:Int!` |
| `updateStatusValidasi` | unverified | `data:StatusValidasiDpPayload!`, `id:Int!` |
| `updateSumberDataMtk` | unverified | `data:SumberDataMtkPayload!`, `id:Int!` |
| `updateSumberDataSpp` | unverified | `data:SumberDataSppPayload!`, `id:Int!` |
| `updateSumberInformasi` | unverified | `data:SumberInformasiPayload!`, `id:Int!` |
| `UpdateTarifMtkUlang` | unverified | `updateTarifMtkUlangInput:UpdateTarifMtkUlangInput!` |
| `updateTingkatMengajar` | unverified | `data:TingkatMengajarPayload!`, `id:Int!` |
| `updateTransferData` | unverified | — |
| `updateTujuanMasuk` | unverified | `data:TujuanMasukPayload!`, `id:Int!` |
| `updateUpbjj` | unverified | `data:UpbjjPayload!`, `id:Int!` |
| `updateYudisiumLawas` | unverified | `id:Int!`, `payload:UpdateYudisiumLawasInput!` |
| `updateZonaWaktu` | unverified | `data:ZonaWaktuPayload!`, `id:Int!` |
| `UpsertBiaya` | unverified | — |
| `validasiBerkasNim` | unverified | `berkas:[InputBerkas!]!`, `idMhs:Int!` |
| `validasiMasterTarifNonSipas` | unverified | `datas:[TarifNonSipasInput!]!` |
| `validasiPenataanRuangUjian` | unverified | — |
