//@category WorldRally

import ghidra.app.util.headless.HeadlessScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.address.AddressRange;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.symbol.FlowType;

import java.io.BufferedWriter;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.StringJoiner;

public class ExportLeProcedures extends HeadlessScript {
    private static String hex(Address address) {
        return Long.toHexString(address.getUnsignedOffset());
    }

    @Override
    protected void run() throws Exception {
        if (analysisTimeoutOccurred()) {
            throw new IllegalStateException("LE analysis timed out for " + currentProgram.getName());
        }
        Path output = Path.of(getScriptArgs()[0]);
        String program = currentProgram.getName();
        try (
            BufferedWriter entries = Files.newBufferedWriter(output.resolve(program + ".entries"),
                StandardOpenOption.CREATE_NEW, StandardOpenOption.WRITE);
            BufferedWriter unresolved = Files.newBufferedWriter(output.resolve(program + ".indirect"),
                StandardOpenOption.CREATE_NEW, StandardOpenOption.WRITE)
        ) {
            for (Function function : currentProgram.getFunctionManager().getFunctions(true)) {
                monitor.checkCancelled();
                if (function.isExternal()) {
                    continue;
                }
                Address entry = function.getEntryPoint();
                StringJoiner body = new StringJoiner(" ");
                for (AddressRange range : function.getBody().getAddressRanges()) {
                    body.add(hex(range.getMinAddress()) + "-" + hex(range.getMaxAddress()));
                }
                Function target = function.getThunkedFunction(false);
                entries.write("%s,%s,%s,%s%n".formatted(hex(entry), function.isThunk(),
                    target == null ? "" : hex(target.getEntryPoint()), body.toString()));

                for (Instruction instruction :
                        currentProgram.getListing().getInstructions(function.getBody(), true)) {
                    FlowType flow = instruction.getFlowType();
                    if (flow.isComputed() && (flow.isCall() || flow.isJump())
                            && instruction.getFlows().length == 0) {
                        unresolved.write("%s,%s,%s%n".formatted(hex(entry),
                            hex(instruction.getAddress()), flow.isCall() ? "call" : "jump"));
                    }
                }
            }
        }
    }
}
