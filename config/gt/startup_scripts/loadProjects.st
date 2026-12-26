| projectsRoot connector |

projectsRoot := 'gitlocal://', (OSPlatform current environment at: 'PROJECTS_ROOT').

"Load projects"
Transcript show: 'LOADING User Projects FROM ', 
	(projectsRoot ifNil: ['<none>']).

"Keep the Futures code and existing instances from the GT release together.
Loading a newer Futures over that image can leave AsyncMutex instances with
locks that its new methods no longer support. Register explicit locks because
the GT release need not register its bundled projects in Metacello."
Metacello new baseline: 'FuturesCore'; lock.
Metacello new baseline: 'Futures'; lock.

"Keep the GT release's Winit bindings and Winit-Morphic renderer together."
Metacello new baseline: 'Winit'; lock.

"Keep the bundled renderer on GT releases with themeable metrics.
The current blur fork predates BlThemeableNumber and its Bloc load removes it."
(Smalltalk globals includesKey: #BlThemeableNumber) ifFalse: [
	Metacello new
		baseline: 'SpartaSkia';
		repository: 'tonel:///opt/git/JupiterJones/gt-blur-workspace/sparta/src';
		onConflictUseIncoming;
		load.
	Metacello new
		baseline: 'Bloc';
		repository: 'tonel:///opt/git/JupiterJones/gt-blur-workspace/Bloc/src';
		onConflictUseLoaded;
		load: #('Bloc-Sparta') ].


Metacello new
	repository: 'github://svenvc/NeoCSV/repository';
	baseline: 'NeoCSV';
	load.

Metacello new
	repository: 'github://svenvc/NeoJSON/repository';
	baseline: 'NeoJSON';
	load.

Metacello new
	repository: projectsRoot, '/Gt4FontAwesome/src';
	baseline: 'Gt4FontAwesome';
	onConflictUseLoaded;
	load.
	
(Smalltalk at: #FontAwesomeMetadataImporter)
	importFromIconsJsonFile: '/Users/jupiter/Downloads/fontawesome-pro-plus-7.3.1-desktop/metadata/icons.json'
			asFileReference
	packageName: 'BVC-FontAwesome-Fonts'
	version: '7.3.1'.

Metacello new
	repository: projectsRoot, '/CatalystDevKit/src';
	baseline: 'CatalystDevKit';
	onConflictUseLoaded;
	load.

Metacello new
	repository: projectsRoot, '/CatalystFoundation/src';
	baseline: 'CatalystPhysics';
	onConflictUseLoaded;
	load.

Metacello new
	repository: projectsRoot, '/CatalystFoundation/src';
	baseline: 'CatalystFoundation';
	onConflictUseLoaded;
	load.

Metacello new
	repository: projectsRoot, '/CatalystRuntime/src';
	baseline: 'CatalystRuntime';
	load.

"Simulation service, portable authority and development conformance models.
Core has no Runtime or ecosystem dependency; tests are development-only."
Metacello new
	repository: projectsRoot, '/catalyst-simulator/src';
	baseline: 'CatalystSimulator';
	onConflictUseLoaded;
	load: #('RuntimeTests').

Metacello new
	repository: projectsRoot, '/catalyst-inventory/src';
	baseline: 'CatalystInventory';
	onConflictUseLoaded;
	load: #('Development').

"Register the project-local Connect before Users resolves its Connect dependency.
Otherwise Users falls back to GitHub and creates a second Iceberg checkout."
Metacello new
	repository: projectsRoot, '/CatalystConnect/src';
	baseline: 'CatalystConnect';
	onConflictUseLoaded;
	load: #('reference' 'tests').

"Users Runtime service and portable examples share the installed Runtime backend."
Metacello new
	repository: projectsRoot, '/catalyst-users/src';
	baseline: 'CatalystUsers';
	onConflictUseLoaded;
	load: #('tests' 'tests-connect').

Metacello new
	repository: projectsRoot, '/CatalystProcess/src';
	baseline: 'CatalystProcess';
	onConflictUseLoaded;
	load.

"Groups development core, Runtime integration, GT views, tests and examples.
This GT-only load does not add Groups to the GemStone installer."
Metacello new
	repository: projectsRoot, '/catalyst-groups/src';
	baseline: 'CatalystGroups';
	onConflictUseLoaded;
	load: #('Development').

Metacello new
	repository: projectsRoot, '/catalyst-architect/src';
	baseline: 'CatalystArchitect';
	onConflictUseLoaded;
	load: #('Core').

"Register local Crafting before resolving the ThatGame catalog. Factories is
a second Tonel root in the same checkout, not a second Iceberg repository."
Metacello new
	repository: projectsRoot, '/catalyst-crafting/src';
	baseline: 'CatalystCrafting';
	onConflictUseLoaded;
	load: #('Core').

Metacello new
	repository: 'tonel://', (OSPlatform current environment at: 'PROJECTS_ROOT'), '/catalyst-crafting/factories/src';
	baseline: 'ThatGameFactories';
	onConflictUseLoaded;
	load: #('Development').

2 seconds wait.

"The optional Fabric composition depends on the domain services above.
Keep GT checkpoints and the BVC deployment profiles outside the checkout."
(FileLocator imageDirectory asFileReference parent / 'config' / 'DevTesting' / 'fabric.json') isFile ifTrue: [
 | profile source |
 profile := STONJSON fromString: (FileLocator imageDirectory asFileReference parent / 'config' / 'DevTesting' / 'fabric.json') contents.
 source := (profile at: 'source') asFileReference.
 (source isAbsolute and: [ (source / 'BaselineOfCatalystFabric') isDirectory ])
    ifFalse: [ Error signal: 'Missing local Fabric source' ].
 Metacello new
    repository: 'tonel://', source fullName;
    baseline: 'CatalystFabric';
    onConflictUseLoaded;
    load: 'Development'.
 (Smalltalk at: #BVCDevKit) iceRepository workingCopy loadPackageNamed: 'BV-Catalyst-DevTesting'.
 (Smalltalk at: #BVCDevTesting) install ].
