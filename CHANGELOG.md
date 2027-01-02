# Changelog

## [0.4.2](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.4.1...v0.4.2) (2027-01-02)


### Build System

* **deps:** bump the python group with 2 updates ([#113](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/113)) ([6c216a6](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/6c216a66b3d4f90e1f5b65d402ef3f272e9bf02c))

## [0.4.1](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.4.0...v0.4.1) (2026-12-25)


### Build System

* **deps:** bump astral-sh/uv from 0.13 to 0.14 ([#103](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/103)) ([76bc082](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/76bc082fb17a77f329c1fde23aca3e5aa510deec))
* **deps:** bump python from 3.12-slim-trixie to 3.15-slim-trixie ([#102](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/102)) ([bd2fcbe](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/bd2fcbe09c33df7332abbabd192eca41c83498f1))
* **deps:** bump the python group across 1 directory with 3 updates ([#104](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/104)) ([fb9b6d2](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/fb9b6d29e06c1e9f5b087f05d77e60078f43aa87))
* **deps:** bump the python group with 3 updates ([#112](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/112)) ([6630c74](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/6630c747a5306bc51f72dc08f2d3bc7c6edcf9b3))

## [0.4.0](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.3.4...v0.4.0) (2026-12-11)


### ⚠ BREAKING CHANGES

* running FVS needs the `local` extra (`pip install "microfvs[local]"`). `microfvs.utils.run_fvs` moves to `microfvs.local`: use `from microfvs import local`, then `local.run(...)`.

### Features

* runs FVS through fvs2py and fvs-runtime ([#88](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/88)) ([046bce8](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/046bce87b089748b25f7fa42a5f51df5f194d263))


### Documentation

* rewrites README and adds CONTRIBUTING.md, AGENTS.md, and hosting guide ([#90](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/90)) ([6742fbb](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/6742fbb5c124ca8bb64cf556bef8f89da9dcd595))


### Build System

* adds PyPI package metadata ([#94](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/94)) ([f09b32e](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/f09b32e60add477a8eca9895119246db4a5670c5))
* **deps:** bump the python group across 1 directory with 2 updates ([#91](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/91)) ([2525c12](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/2525c121663a20c96460d122966f972711991e58))
* drops the usfs-fvs base image ([#92](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/92)) ([99e2123](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/99e2123d0df77f5ef74788b3d82d218081831853))

## [0.3.4](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.3.3...v0.3.4) (2026-12-09)


### Bug Fixes

* keep stand stock sort working with pandas 3.1 ([#86](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/86)) ([3ff086d](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/3ff086ddf9e02ebc9ebbd11da8038620719b9b5a))


### Build System

* **deps:** bump astral-sh/uv from 0.7 to 0.13 ([#83](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/83)) ([cb6d516](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/cb6d516d4f96d0609114fd5e6086fbd6128c19b7))
* **deps:** bump versions for 12 Python packages ([#84](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/84)) ([2f3a7d9](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/2f3a7d919b1f64aa3312aa957dba5d699f99f90a))

## [0.3.3](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.3.2...v0.3.3) (2026-12-09)


### Features

* **chart:** optional CPU HorizontalPodAutoscaler, enabled in dev and prod ([#78](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/78)) ([3f8ccc9](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/3f8ccc994ee741d6f985d48bd1cc06d257e38b87))


### Build System

* **deps:** bump filelock from 4.2.1 to 4.3.0 ([#79](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/79)) ([1fc7524](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/1fc75244d21f896b0179345cd72f31402af6e364))

## [0.3.2](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.3.1...v0.3.2) (2026-11-24)


### Bug Fixes

* keep MicroFVS serving through node drains and rollouts ([#75](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/75)) ([3b86136](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/3b86136cada170e605d6c551f6b7ba1c896c7030))


### Documentation

* add public-repo guidelines for contributors and agents ([#76](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/76)) ([7fd5225](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/7fd522527b3566a3c5c064914ae7ab72e0b7995a))

## [0.3.1](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.3.0...v0.3.1) (2026-11-15)


### Build System

* **deps:** bump tornado from 6.6 to 6.6.1 ([#73](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/73)) ([cadd206](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/cadd20664f1b4465be90597a24498ddb726d9b57))

## [0.3.0](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.2.1...v0.3.0) (2026-11-10)


### ⚠ BREAKING CHANGES

* move FastAPI and uvicorn into a server extra ([#70](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/70))

### Features

* add MicroFVSClient ([#68](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/68)) ([fd46072](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/fd46072cb1311d046ae7b123cdc2d955aa51f281))
* authentication for MicroFvsClient ([#69](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/69)) ([057c3f2](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/057c3f29e0b94d137a2ffff8972f707f3dfaddbf))
* move FastAPI and uvicorn into a server extra ([#70](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/70)) ([f75c106](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/f75c1063c2b0343fe5eeb45864e9cd4ada547445))


### Bug Fixes

* update keyfile and treatment handling to raise 422 on validation errors ([#66](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/66)) ([fcc0d16](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/fcc0d16ad613f834c543cb6347cfa6dfb28ab2bf))


### Documentation

* document the Python client ([#71](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/71)) ([d75300d](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/d75300d16504c332ef10a426cd0f81a003da18d0))


### Build System

* **deps:** bump tornado from 6.5.9 to 6.6 ([#64](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/64)) ([92307e4](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/92307e40f4fe2c64a49630cb8c2f2f3853b7b5a8))

## [0.2.1](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.2.0...v0.2.1) (2026-10-25)


### Build System

* **deps:** bump anyio from 4.14.0 to 4.14.2 ([#55](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/55)) ([62cf4e5](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/62cf4e58e893bf3e75fbb848870a95e97a60d1d7))
* **deps:** bump certifi from 2026.5.20 to 2026.10.19 ([#63](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/63)) ([c5d5101](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/c5d510185b7311e5845a1408bda45e92b4dd0599))
* **deps:** bump filelock from 3.29.4 to 4.2.1 ([#62](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/62)) ([768defa](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/768defa3b7d72370fcefc8f3c9e92c4ca9305c3b))
* **deps:** bump httpcore2 from 2.4.0 to 2.10.0 ([#53](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/53)) ([8b73d94](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/8b73d94ebd266d955d0a31a86ce180d7806df01e))
* **deps:** bump httpx2 from 2.10.0 to 2.12.0 ([#54](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/54)) ([63c0e9a](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/63c0e9a76b5d8d1f9e2d4582cf59f50299f68fc3))
* **deps:** bump tornado from 6.5.7 to 6.5.8 ([#52](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/52)) ([55e881e](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/55e881ee4840127c8e937fb3beb9659ad076aa03))
* **deps:** bump tornado from 6.5.8 to 6.5.9 ([#60](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/60)) ([3ed45fb](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/3ed45fb14b66c2548f5a1f99bec78f7921d5a439))
* **deps:** bump urllib3 from 2.7.0 to 2.8.0 ([#58](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/58)) ([98ba0d9](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/98ba0d9bf83f7b2bc47fabfb3e472334b2cc3595))
* **deps:** bump virtualenv from 21.5.1 to 21.14.13 ([#61](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/61)) ([65ce4c4](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/65ce4c4ad3c954e6bad301db6dce4097e84c6bf2))

## [0.2.0](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.1.4...v0.2.0) (2026-09-01)


### ⚠ BREAKING CHANGES

* relicense from CC BY-NC-SA 4.0 to MIT ([#49](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/49))

### Features

* relicense from CC BY-NC-SA 4.0 to MIT ([#49](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/49)) ([7f4ec41](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/7f4ec413affff39adaa316f24064638c0f43ab8d))


### Bug Fixes

* correct OCI provenance labels inherited from the FVS base image ([#50](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/50)) ([e80427e](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/e80427ef8ecbd58d15d18449c4b5690eb822f4ed))

## [0.1.4](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.1.3...v0.1.4) (2026-08-25)


### Features

* deploy via GitOps with a Helm chart rendered by CI ([#46](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/46)) ([6f1c4cf](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/6f1c4cfaa5fe9598875a0a1b38d362141753e9d2))


### Bug Fixes

* **ci:** grant the reusable deploy jobs the permissions they request ([#47](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/47)) ([b71ba4f](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/b71ba4f0c9f2c75a27fcfe10ebfa50f2b0d047bb))

## [0.1.3](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.1.2...v0.1.3) (2026-07-29)


### Bug Fixes

* rebuild published image to clear base-image CVEs ([#44](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/44)) ([ed8f3d8](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/ed8f3d8bf0752e848ecaaa67a352b1398373be56))

## [0.1.2](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.1.1...v0.1.2) (2026-07-22)


### Bug Fixes

* patch base-image OS vulnerabilities in container build ([#41](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/41)) ([6ded574](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/6ded574da1dd3d1233e24302acad94229b97da3c))

## [0.1.1](https://github.com/Vibrant-Planet-Open-Science/microfvs/compare/v0.1.0...v0.1.1) (2026-07-20)


### Bug Fixes

* bumps FVS_TAG to FS2026.2 ([#38](https://github.com/Vibrant-Planet-Open-Science/microfvs/issues/38)) ([bcb3a62](https://github.com/Vibrant-Planet-Open-Science/microfvs/commit/bcb3a623de47066a6d5f4caabf0ad95931fa0b6a))
