const path = require('path');
const fs = require('fs');
const solc = require('solc');

const contractPath = path.resolve(__dirname, 'traceability_contract.sol');
const source = fs.readFileSync(contractPath, 'utf8');

const input = {
    language: 'Solidity',
    sources: {
        'traceability_contract.sol': {
            content: source,
        },
    },
    settings: {
        outputSelection: {
            '*': {
                '*': ['*'],
            },
        },
    },
};

const output = JSON.parse(solc.compile(JSON.stringify(input)));

const abi = output.contracts['traceability_contract.sol']['Traceability'].abi;

fs.writeFileSync(path.resolve(__dirname, 'abi.json'), JSON.stringify(abi));
